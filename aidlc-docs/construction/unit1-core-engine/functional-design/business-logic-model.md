# Unit 1: Core Engine — ビジネスロジックモデル

## 処理フロー概要

```
入力: サンプルデータ（S3）+ 設定 JSON
  │
  v
[1] Config Loader
  │ Config
  v
[2] Sample Adapter Layer
  │ Issue[], Conversation[], Role[], Milestone[]
  v
[3] Decision Wait Detector (keyword)
  │ DecisionSignal[]
  v
[4] Context Packet Builder
  │ ContextPacket (dependency_graph 含む)
  v
[5] Metric Calculator
  │ MetricResult[]
  v
[6] Scorer
  │ ScoredItem[]
  v
[7] Action Classifier
  │ ClassifiedAction[]
  v
出力: ActionQueueResponse
```

---

## [1] Config Loader

1. S3 から設定 JSON を読み込む
2. 必須フィールドの存在チェック
3. 欠損フィールドはデフォルト値で補完
4. Config オブジェクトを返す

**デフォルト値:**
```json
{
  "reference_date": "（システム日時）",
  "weights": { "impact": 0.40, "urgency": 0.30, "decision_need": 0.20, "actor_leverage": 0.10 },
  "normalization_max": {
    "delay_days": 30, "stagnation_days": 14, "blocked_days": 14,
    "decision_age_days": 14, "downstream_count": 10, "downstream_depth": 5
  },
  "escalation_thresholds": {
    "decision_age_report": 2, "decision_age_consult": 5, "decision_age_escalate": 5
  }
}
```

---

## [2] Sample Adapter Layer

各 Adapter は以下の 3 ステップを実行：

1. **Load**: S3 からファイルを読み込み、パース（JSON / YAML）
2. **Validate**: 必須フィールドの存在チェック
   - 欠損だが推定可能 → デフォルト値で補完 + 警告ログ
   - 欠損で推定不可能 → そのレコードをスキップ + 警告ログ
   - ファイル自体が壊れている → エラーで停止
3. **Normalize**: 日付形式の統一、文字列のトリム等

**補完ルール:**
| フィールド | 欠損時の補完 | Confidence への影響 |
|---|---|---|
| due_date | null（due_date_missing = true） | medium → low |
| assignee | null（assignee_missing = true） | medium → low |
| status_changed_at | created_at で代替 | なし |
| blocked_since | null（blocked_days = 0） | なし |
| dependencies | []（後続影響なし） | なし |
| comments | []（判断待ち検出不可） | medium → low |

---

## [3] Decision Wait Detector (keyword)

会話ログ + チケットコメントからキーワードベースで判断待ちを検出。

**検出キーワード:**

| カテゴリ | キーワード |
|---|---|
| 判断待ち | 確認待ち, 判断待ち, 仕様確認, 方針待ち, 決めてほしい, 判断お願い |
| 選択肢 | A案, B案, C案, 案1, 案2, どちらで進める, どっちにする |
| レビュー待ち | レビュー待ち, レビューお願い, 確認お願い, チェックお願い |
| 承認待ち | 承認待ち, 承認お願い, 許可待ち |
| 曖昧 | 未確定, 保留, 仮, TBD, 要検討, 要確認 |

**検出ロジック:**
```
for each issue:
  1. issue.comments のテキストを走査
  2. related_conversations のメッセージを走査
  3. キーワードマッチ → DecisionSignal を生成
  4. option_count_detected = "A案" "B案" 等のカウント
  5. decision_age_days = reference_date - 最初のキーワード検出日
  6. confidence:
     - 複数カテゴリでマッチ → "high"
     - 1カテゴリのみ → "medium"
     - 曖昧カテゴリのみ → "low"
```

---

## [4] Context Packet Builder

1. Issue[], Conversation[], Role[], Milestone[], DecisionSignal[] を受け取る
2. **依存グラフ構築**: Issue.dependencies から隣接リスト（edges 配列）を構築
3. **循環依存検出**: DFS でサイクルを検出。循環に含まれるノードに `circular_dependency = true` をマーク
4. **Issue ↔ Conversation 関連付け**: related_issues フィールドで紐付け
5. **BlockType 初期分類**:

```
if issue.status == "blocked" || issue.blocked_since != null:
  block_type = "dependency"
elif DecisionSignal.decision_required == true:
  block_type = "decision"
elif issue.delay_days > 0 || issue.status_stagnation_days > threshold:
  block_type = "issue"
elif milestone_days_left < threshold && total_float < threshold:
  block_type = "risk"
else:
  block_type = "issue" (デフォルト)
```

6. ContextPacket を返す

---

## [5] Metric Calculator

### A. 状態検知指標

```
delay_days = max(0, reference_date - issue.due_date)
  ※ due_date が null → delay_days = 0, due_date_missing = true

status_stagnation_days = reference_date - issue.status_changed_at

blocked_days = issue.blocked_since != null
  ? reference_date - issue.blocked_since
  : 0

last_updated_days = reference_date - issue.updated_at

due_date_missing = issue.due_date == null
assignee_missing = issue.assignee == null
```

### B. 影響範囲指標

```
dependency_graph から BFS で計算:

downstream_count = BFS(issue_id).reachable_count
  ※ 循環依存のノード → downstream_count = -1 (計算不能)

downstream_depth = BFS(issue_id).max_depth
  ※ 循環依存のノード → downstream_depth = -1

free_float = min(後続タスクの due_date) - issue.due_date - 1
  ※ 後続タスクがない → free_float = Infinity (影響なし)

total_float = milestone.due_date - (issue.due_date + downstream_depth * avg_task_duration)
  ※ 簡易計算。avg_task_duration はデフォルト 3 日

critical_path_flag = total_float <= 0

milestone_days_left = min(関連 milestone.due_date) - reference_date

release_impact = 関連 milestone が存在するか
```

### C. 判断待ち指標

DecisionSignal から直接マッピング:
```
decision_required = signal.decision_required
decision_age_days = signal.decision_age_days
option_count_detected = signal.option_count_detected
ambiguity_signal = signal.ambiguity_signal
review_waiting_signal = signal.review_waiting_signal
approval_waiting_signal = signal.approval_waiting_signal
```

### D. リスク指標

```
delivery_impact:
  delay_days > 0 && critical_path_flag → 1.0
  delay_days > 0 && !critical_path_flag → 0.5
  else → 0.0

customer_visible, quality_risk, scope_impact, cost_impact:
  Level 2: チケットラベル・コメントからキーワード検出
    "顧客", "customer", "ユーザー影響" → customer_visible = 0.8
    "品質", "バグ", "不具合" → quality_risk = 0.8
    "スコープ", "追加要件", "仕様変更" → scope_impact = 0.8
  Level 3: キーワード未検出 → デフォルト値 0.3

risk_probability:
  blocked_days > 5 → 0.8
  stagnation_days > 7 → 0.6
  delay_days > 3 → 0.5
  else → 0.2

risk_impact = max(delivery_impact, customer_visible, quality_risk)
```

---

## [6] Scorer

### 正規化

各指標を 0〜1 に正規化（Config.normalization_max を使用）:
```
normalize(value, max) = min(1.0, max(0.0, value / max))
```

循環依存で計算不能（-1）の場合 → 0.5（中間値）として扱い、Confidence を "low" に

### サブスコア計算

Scoring Policy v0.1 の係数を適用:

```
Impact Score = normalize(
  2 * downstream_count +
  3 * milestone_impact +
  4 * release_impact +
  5 * customer_visible +
  4 * quality_risk +
  4 * exceeds_total_float
, max_impact)

Urgency Score = normalize(
  3 * delay_days +
  2 * blocked_days +
  4 * milestone_near +
  3 * status_stagnation_days
, max_urgency)

Decision Need Score = normalize(
  5 * decision_required +
  3 * option_count_detected +
  3 * ambiguity_signal +
  2 * approval_waiting_signal
, max_decision)

Actor Leverage Score (P0 簡易版) = normalize(
  downstream_count * 2 +
  (assignee_missing ? 0 : 1) * 3
, max_actor)
```

※ `milestone_impact` = milestone_days_left <= 5 ? 1 : 0
※ `milestone_near` = milestone_days_left <= 3 ? 1 : 0
※ `exceeds_total_float` = total_float <= 0 ? 1 : 0

### PM Action Priority Score

```
priority_score = (
  weights.impact * impact_score +
  weights.urgency * urgency_score +
  weights.decision_need * decision_need_score +
  weights.actor_leverage * actor_leverage_score
) * 100
```

### Confidence 算出

```
confidence_factors = [
  !due_date_missing,
  !assignee_missing,
  !circular_dependency,
  decision_signal.confidence != "low",
  comments.length > 0
]

true_count = confidence_factors.filter(f => f).length

if true_count >= 4: "high"
elif true_count >= 2: "medium"
else: "low"
```

---

## [7] Action Classifier

### 分類ルール（優先順位付きフォールスルー）

上から順に評価。最初にマッチしたものが主分類:

```
1. エスカレーション:
   total_float <= 0 (exceeds_total_float)
   OR (milestone_days_left <= 3 AND delay_days > 0)
   OR release_impact AND delay_days > 3
   OR customer_visible >= 0.8
   OR (decision_age_days > escalation_thresholds.decision_age_escalate AND decision_required)

2. 相談:
   decision_required AND decision_age_days > escalation_thresholds.decision_age_report
   OR option_count_detected >= 2
   OR ambiguity_signal AND stagnation_days > 3

3. 共有:
   downstream_count > 0 AND delay_days > 0 AND NOT decision_required
   OR blocked_days > 0 AND downstream_count > 0

4. 報告:
   delay_days > 0 AND downstream_count == 0 AND NOT decision_required
   OR stagnation_days > 5 AND NOT decision_required

5. 保留:
   confidence == "low"
   OR (due_date_missing AND assignee_missing AND comments.length == 0)

6. 通知不要:
   上記いずれにも該当しない
```

### 時間経過による自動昇格（P1b だが、ルールは P0 で定義）

```
if decision_required:
  if decision_age_days <= thresholds.decision_age_report:
    → 報告に留める
  elif decision_age_days <= thresholds.decision_age_consult:
    → 相談に昇格
  else:
    → エスカレーション候補に昇格
```

### 副分類（evidence / reason tags）

主分類以外にマッチした分類を secondary_classifications に格納。
各マッチに対して Evidence（source, detail, metric）を生成。

```
reason_tags の例:
  ["遅延5日", "後続3件ブロック", "マイルストーン残2日", "判断待ち4日"]
```
