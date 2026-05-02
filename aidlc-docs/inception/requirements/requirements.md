# Project Action Router — 催促ゼロ、判断待ちゼロ 要件定義書

## Intent Analysis Summary

| 項目 | 内容 |
|---|---|
| **プロダクト名** | Project Action Router |
| **タグライン** | 催促ゼロ、判断待ちゼロ |
| **リクエストタイプ** | New Project（Greenfield） |
| **スコープ** | Multiple Components |
| **複雑度** | Complex |
| **要件分析の深さ** | Comprehensive |
| **ハッカソン** | AWS Summit Japan 2026 AI-DLC ハッカソン |
| **テーマ** | 「人をダメにするサービス」 |

---

## 目次

**【What — 何を作るか】**
- [1. ビジネス Intent](#1-ビジネス-intent)
- [2. 独立性と Amazon Quick との関係](#2-独立性と-amazon-quick-との関係)
- [3. 対象ユーザー](#3-対象ユーザー)

**【How — どう作るか】**
- [4. PM / PdM 判断モデル](#4-pm--pdm-判断モデル)
- [5. 機能要件](#5-機能要件)
- [6. 非機能要件](#6-非機能要件)

**【Plan — いつ・どこまで作るか】**
- [7. 2 段階開発プラン](#7-2-段階開発プラン)
- [8. 書類審査の観点](#8-書類審査の観点)

**【Context — 背景・整合性】**
- [9. PMBOK との整合性](#9-pmbok-との整合性)
- [10. 入出力仕様](#10-入出力仕様)
- [11. エンタープライズ拡張性](#11-エンタープライズ拡張性)
- [12. MVP 非スコープ](#12-mvp-非スコープ)

**【Future — 将来・デモ】**
- [13. Phase 3: 実運用接続プラン](#13-phase-3-実運用接続プランハッカソン後)
- [14. Demo Scenario](#14-demo-scenario)

**【Engineering — 設計・品質】**
- [15. Adapter Strategy](#15-adapter-strategy)
- [16. Acceptance Criteria](#16-acceptance-criteria)
- [17. Test Strategy](#17-test-strategy)
- [18. Fallback Policy](#18-fallback-policy)

---

## 1. ビジネス Intent

### 1.1 一言 Intent

> PM / PdM が探さなくても、聞かなくても、催促しなくても、プロジェクトの詰まり・判断待ち・後続影響を検出し、誰に何を相談し、誰に何を決めてもらうべきかまで出す。

### 1.2 詳細 Intent

Redmine/Jira のようなチケット情報、Teams/Slack のような会話ログ、体制図やロール情報をもとに、遅延・判断待ち・後続影響・リスクを検出し、担当者には「誰に何を相談すべきか」を、PM には「今日どこに介入すべきか」を根拠付きで提示する。

さらに、PM / PdM が意思決定に必要な材料を揃え、「誰に何を決めてもらうか」まで出す。

PM が日常的に行っている情報収集・催促・整理・確認をゼロにし、PM が本来価値を出すべき意思決定・調整・リスク対応に集中できる状態を作る。

### 1.3 テーマ適合性

「人をダメにする」= **催促ゼロ**。PM が探し回らなくても、メンバーに聞かなくても、催促しなくても、必要な報告・相談・エスカレーションが自然に上がる状態を作る。

- **探さなくていい** — AI がチケット・会話・体制図から詰まりを自動検出
- **聞かなくていい** — 担当者に「誰に何を相談すべきか」を直接提示
- **催促しなくていい** — PM Action Queue で「今日介入すべき箇所」が根拠付きで並ぶ

#### 「催促ゼロ」の定義

「AI が勝手に催促する」ではない。**催促対象の検出、宛先選定、文面作成までを AI が担い、PM は承認するだけ**。AI は判断しない。判断候補を提示する。最終的な送信・エスカレーションの実行は人間が行う。

### 1.4 類似サービスとのポジショニング

| サービス | 役割 |
|---|---|
| **プロジェクト引継ぎ AI** | 過去の文脈を理解し、新しい人がキャッチアップできるようにする |
| **Amazon Quick** | メール・ファイル・カレンダー・会話を横断して文脈を集める汎用 AI |
| **Project Action Router（本サービス）** | 現在の停滞・判断待ち・後続影響を検出し、今日誰を動かすべきかを決める |

### 1.5 成功基準（ゴール）

**Phase 1（5/30 予選）:**
- サンプルデータに対して、4 分類（Issue / Risk / Decision / Dependency）の判定が正しく動作する
- PM Action Queue に優先度順でアクションが並び、根拠（evidence / reason tags）が表示される
- エスカレーション候補に Escalation Package（選択肢・推奨案・トレードオフ・判断期限）が付く
- 担当者ビューで「誰に何を相談すべきか」が表示され、送信用文面が生成される
- 「催促ゼロ」のコンセプトがデモで伝わる（通知不要の判定を含む）

**Phase 2（6/26 決勝）:**
- AWS 上にデプロイされ、安定動作する
- チャットで判定根拠を対話的に掘り下げられる（「なぜエスカレーション？」「A案とB案のトレードオフは？」）
- Quick MCP 連携口が動作し、協業ストーリーをデモできる
- Communication Policy の通知レベルが表示される

**プロダクトとしてのゴール:**
- PM の情報収集・催促・整理にかかる時間を体感的にゼロに近づける
- 「誰に何を決めてもらうか」まで構造化して出せる
- 犯人探しではなく「解消キーパーソン」として建設的なコミュニケーションを促進する

### 1.6 Judge Pitch

> Project Action Router は、チケットを作る AI でも、会話を要約する AI でもない。
> チケット・会話・体制図から、プロジェクトの詰まりを検出し、
> PM / PdM が今日取るべきアクションに変換する AI エージェントである。
>
> PM / PdM は、朝に Action Queue を見るだけで、
> 誰を動かすべきか、何を決めてもらうべきか、どんな文面で依頼すべきかがわかる。

---

## 2. 独立性と Amazon Quick との関係

### 2.0 Project Action Router の独立性

**Project Action Router は単独で完結するプロダクトである。** Amazon Quick やその他の特定サービスに依存しない。

- サンプルデータ（JSON / YAML）を入力すれば、単体で判定・分類・文面生成まで動作する
- 将来的に Jira / Redmine / Backlog / Slack / Teams など任意のプロジェクト管理ツールと連携可能な設計
- Quick は連携先の一つであり、唯一の連携先ではない
- REST API を公開するため、Quick 以外の MCP クライアント、Slack Bot、Teams Bot、CI/CD パイプライン、他の AI アシスタントからも呼び出し可能

以下のセクションでは、ハッカソンの文脈で Quick との差別化・協業を整理しているが、これは Project Action Router が Quick に依存することを意味しない。

### 2.1 Amazon Quick 調査結果（2026年5月時点）

#### Quick の全体像
Amazon QuickSight がリブランドされ、単体の BI サービスから包括的なアナリティクス＆AI プラットフォームに拡張されたもの。6 つの統合機能を持つ：Amazon Quick Sight（データ可視化）、Amazon Quick Research（深掘り分析）、Amazon Quick Flows（ワークフロー自動化）、Amazon Quick Automate（定型業務自動化）、Amazon Quick Index（データディスカバリー）、Apps in Amazon Quick（自然言語 Web アプリ構築）。

#### Quick Desktop の状態

| 項目 | 状態 |
|---|---|
| **リリース状態** | **プレビュー版（GA ではない）** |
| **利用可能アカウント** | Free / Plus / Professional / Enterprise |
| **アーキテクチャ** | ローカルファースト（AI バックエンドはローカル実行） |
| **データ保存先** | ローカル（`~/.quickwork/`） |

#### Quick Desktop の主要機能（Project Action Router に関連するもの）

| 機能 | 利用可否 | 詳細 |
|---|---|---|
| MCP サーバー接続 | ✅ | Local / Import / Remote の 3 種類。Kiro の mcp.json インポート可能 |
| スケジュールエージェント | ✅ | 定期実行（15分〜週次）。MCP ツールをアタッチ可能。ローカル実行 |
| カスタムスキル | ✅ | SKILL.md でワークフロー定義。ツール付きスキルも作成可能 |
| Activity Feed | ✅ | Slack/メール/カレンダーから優先度付きフィード生成 |
| ナレッジグラフ | ✅ | 人物・プロジェクト・チャネル等の関係性を自動抽出 |
| REST API 連携 | ✅ | OAuth / API Key / 認証なし対応。GET/POST/PUT/DELETE |
| ブラウザ自動化 | ✅ | Chrome 制御、フォーム入力、データ抽出 |

#### Quick Web の主要機能

| 機能 | 利用可否 | 詳細 |
|---|---|---|
| Apps 構築 | ✅ | 自然言語で Web アプリ生成。Author Pro 以上が必要 |
| Action Connector | ✅ | 100+ プリビルト（Jira, Slack, Outlook 等）。REST API / MCP カスタムコネクタも可 |
| Quick Sight 埋め込み | ✅ | ダッシュボードをアプリに埋め込み |
| カスタムチャットエージェント | ✅ | スペース（ナレッジ）+ アクションコネクタをツールとして使用 |
| Quick Automate | ✅ | Professional / Enterprise のみ。カスタムエージェント（Fast/Pro/Custom モード） |

#### Quick の制約・注意点

- **Desktop はプレビュー版** → 本番利用は推奨されない。機能・API が変更される可能性あり
- MCP は **60 秒タイムアウト制限**あり
- Apps in Quick は **Author Pro 以上**が必要
- Quick Automate は **Professional / Enterprise アカウントのみ**
- Apps と Flows の**直接連携はない**（Space 経由で間接連携）
- ツールリストは初回登録後**静的**（サーバー側の変更を反映するには再作成が必要）

### 2.2 MVP での Quick 採用判断

**結論: MVP では Amplify で独立アプリとして構築し、Quick との連携口（MCP サーバー）のみ用意する。**

#### 判断根拠

| 判断要素 | 詳細 |
|---|---|
| **Quick Desktop が GA ではない** | プレビュー版のため、ハッカソンのデモ基盤として依存するにはリスクが高い |
| **Quick Apps は Author Pro 以上** | アカウント要件が限定的。審査員・デモ環境での再現性に懸念 |
| **Quick Automate は Professional/Enterprise のみ** | 同上。Free/Plus では利用不可 |
| **MCP 60 秒タイムアウト** | 判定ロジック + Bedrock 呼び出しが 60 秒以内に収まる保証がない |
| **Amplify の安定性** | GA サービスであり、デプロイ・ホスティングが安定。決勝の AWS 上デプロイ要件にも確実に対応可能 |
| **独立性** | Quick の GA 状況やアカウント種別に依存せず、単体でデモが成立する |

#### Quick との協業ストーリー（デモ・プレゼン用）

独立アプリとして構築しつつ、以下の協業シナリオをデモ・プレゼンで説明する：

1. Project Action Router の API を MCP サーバーとして公開 → Quick Desktop のスケジュールエージェントから定期呼び出し可能
2. Quick が「文脈を集める」→ Project Action Router が「管理アクションに変換する」という役割分担
3. Quick の Activity Feed に Project Action Router の判定結果を流す
4. Quick のナレッジグラフと Project Action Router の体制図・ロール情報を将来的に統合

### 2.3 差別化

| 観点 | Amazon Quick | Project Action Router |
|---|---|---|
| **役割** | 文脈を集める汎用 AI アシスタント | 文脈を PM 管理アクションに変換する専門レイヤー |
| **判定** | なし（ユーザーが判断） | 報告/共有/相談/エスカレーションを構造化判定 |
| **スコアリング** | なし | PM Action Priority Score（ルールベース＋数値計算） |
| **後続影響** | なし | 依存グラフから機械的に後続タスク遅延を計算 |
| **Action Queue** | Activity Feed（汎用） | PM 専用 Action Queue（今日介入すべきリスト） |
| **判定根拠** | なし | Confidence 別軸 + evidence/reason tags |
| **block_resolution_power** | なし | 「誰を動かすと最も効果的か」を数値化 |
| **意思決定パッケージ** | なし | 選択肢・推奨案・トレードオフ・判断期限を構造化 |

---

## 3. 対象ユーザー

### 3.1 主ユーザー
- プロジェクトマネージャー / プロジェクトリーダー
- プロダクトマネージャー（PdM）
- チームリーダー / 開発リーダー

### 3.2 副ユーザー
- 開発メンバー / QA 担当
- PO / 業務担当 / Tech Lead / 顧客窓口 / スポンサー

---

## 4. PM / PdM 判断モデル

### 4.1 詰まりの 4 分類（内部モデル）

Project Action Router は、検出した詰まりを以下の 4 種類に分けて扱う。Action Queue では統合表示するが、内部データモデルは分離する。

| 分類 | 定義 | 例 |
|---|---|---|
| **Issue** | すでに発生している問題 | 遅延、品質不具合、ブロック状態 |
| **Risk** | 今後発生する可能性がある問題 | マイルストーン超過の兆候、依存先の不安定さ |
| **Decision** | 意思決定待ち | 仕様判断、優先順位判断、技術選定 |
| **Dependency** | 他タスク・他者に依存している詰まり | レビュー待ち、承認待ち、外部チーム待ち |

### 4.2 各項目に付与する属性

```json
{
  "type": "issue | risk | decision | dependency",
  "value_impact": {
    "schedule_impact": "high | medium | low | none",
    "quality_impact": "high | medium | low | none",
    "customer_value_impact": "high | medium | low | none",
    "business_value_impact": "high | medium | low | none",
    "release_goal_impact": "high | medium | low | none"
  },
  "decision_owner": "PM | PO | TechLead | Sponsor | Customer",
  "decision_deadline": {
    "decision_needed_by": "2026-05-15",
    "latest_decision_date": "2026-05-18",
    "decision_slack_days": 3
  },
  "decision_options": [
    {
      "option": "A案: API設計を簡略化",
      "pros": "納期維持",
      "cons": "拡張性が下がる",
      "recommended": true
    },
    {
      "option": "B案: 完全設計を維持",
      "pros": "拡張性維持",
      "cons": "納期3日遅延",
      "recommended": false
    }
  ],
  "recommended_action": "PO に A案/B案の判断を 5/15 までに依頼",
  "evidence": ["チケット#101のコメント", "Slack #dev-api 5/1の会話"],
  "confidence": "high | medium | low"
}
```

### 4.3 Escalation Package

エスカレーション候補には、以下の意思決定パッケージを構造化して出す。「確認してください」ではなく「A/B どちらを採るか決めてください」にする。

1. **何が起きているか**（Issue / Risk の要約）
2. **何に影響するか**（Value Impact: 納期・品質・顧客価値・事業価値）
3. **いつまでに決める必要があるか**（Decision Deadline）
4. **誰が意思決定者か**（Decision Owner）
5. **選択肢は何か**（Decision Options + トレードオフ）
6. **推奨案は何か**（Recommended Action + 根拠）
7. **判断しない場合どうなるか**（放置シナリオ）

### 4.4 Communication Policy（通知方針）

報告/共有/相談/エスカレーションに加え、**通知抑制**の方針を持つ。「催促ゼロ」を実現するには、むしろ通知を減らす設計が必要。

| 通知レベル | 条件 | 例 |
|---|---|---|
| **即時通知** | エスカレーション + decision_slack_days ≤ 1 | クリティカルパス上の判断待ち |
| **今日中に通知** | 相談 + decision_slack_days ≤ 3 | 仕様判断待ち |
| **Daily Standup で扱う** | 共有 + 後続影響あり | 軽微な遅延の共有 |
| **週次報告で十分** | 報告 + 自己解決見込み | 進捗報告 |
| **通知不要** | 正常 or 影響なし | 問題なしのチケット |
| **保留** | 情報不足で判定不能 | Confidence が低すぎる |

### 4.5 Governance Guardrail

- **AI は判断しない。判断候補を提示する。** 最終的な送信・エスカレーションの実行は人間が行う
- AI が勝手にエスカレーションしない
- AI が勝手に通知を送信しない
- すべての判定に根拠（evidence）と信頼度（confidence）を付与する
- Confidence が低い場合は「PM 自身で確認を推奨」と明示する

### 4.6 Anti-Blame Design（犯人探し回避）

- 表示名は「詰まりの原因者」ではなく **「解消キーパーソン」**
- 文面は「あなたが止めています」ではなく **「この確認が完了すると後続が進みます」**
- block_resolution_power の UI 表示名は **「詰まり解消効果」** または **「この人を動かすと進む件数」**
- スコアリングは「誰が悪いか」ではなく「誰を動かすと最も効果的か」を示す

### 4.7 Outcome Feedback Loop（Phase 2）

AI が出したアクションが本当に効いたかを記録する。MVP では対象外だが、データモデルに拡張ポイントを残す。

| フィードバック | 意味 |
|---|---|
| sent | 文面を送信した |
| not_sent | 送信しなかった |
| resolved | 詰まりが解消された |
| unresolved | 解消されなかった |
| false_positive | 誤検出だった |
| wrong_owner | 宛先が間違っていた |
| too_noisy | 通知が多すぎた |

---

## 5. 機能要件

### FR-01: Project Data Loader
- Redmine 風 issue JSON、Teams 風 conversation JSON、体制図 YAML、カレンダー/マイルストーン JSON を読み込む
- 入力データの正規化
- プロジェクト単位の Context Packet 生成

### FR-02: Context Packet Builder
- 複数データソースを 1 つの文脈パケットに統合
- チケット・会話・ロール・マイルストーンの関連付け
- 詰まりの 4 分類（Issue / Risk / Decision / Dependency）への初期分類

#### Context Packet スキーマ（概要）

```json
{
  "project": "Sample Project",
  "generated_at": "2026-05-15T09:00:00Z",
  "issues": [
    {
      "id": "#101",
      "title": "API設計レビュー",
      "status": "in_review",
      "assignee": "tanaka",
      "due_date": "2026-05-10",
      "dependencies": ["#102", "#103"],
      "related_conversations": ["conv-001"]
    }
  ],
  "conversations": [
    {
      "id": "conv-001",
      "source": "slack",
      "channel": "#dev-api",
      "participants": ["tanaka", "suzuki"],
      "messages": [],
      "related_issues": ["#101"]
    }
  ],
  "roles": [
    {
      "name": "tanaka",
      "role": "TechLead",
      "area": "API設計",
      "reports_to": "pm_yamada",
      "skills": ["API設計", "Go", "AWS"]
    }
  ],
  "milestones": [
    {
      "name": "API完成",
      "due_date": "2026-05-20",
      "related_issues": ["#101", "#102", "#103"]
    }
  ],
  "dependency_graph": {
    "nodes": ["#101", "#102", "#103", "#104"],
    "edges": [
      { "from": "#101", "to": "#102", "type": "blocks" },
      { "from": "#101", "to": "#103", "type": "blocks" }
    ]
  }
}
```

依存グラフは **隣接リスト（edges 配列）** で表現する。MVP ではメモリ内で BFS/DFS により downstream_count、downstream_depth、critical_path_flag を計算する。

### FR-03: Metric Calculator
- **A. 状態検知指標（Phase 1 P0）**: delay_days, status_stagnation_days, blocked_days, last_updated_days, due_date_missing, assignee_missing
- **B. 影響範囲指標（Phase 1 P0）**: downstream_count, downstream_depth, free_float, total_float, critical_path_flag, milestone_days_left, release_impact（簡易依存グラフベース）
- **C. 判断待ち・相談必要性指標（Phase 1 P0）**: decision_required, decision_age_days, option_count_detected, ambiguity_signal, review_waiting_signal, approval_waiting_signal
  - 会話ログからの判断待ち検出は LLM（Bedrock）を使用
  - 検出キーワード例：確認待ち、判断待ち、仕様確認、方針待ち、レビュー待ち、承認待ち、未確定、保留、どちらで進めるか、A案、B案、決めてほしい
- **D. リスク指標（Phase 1 P0）**: customer_visible, quality_risk, scope_impact, cost_impact, delivery_impact, risk_probability, risk_impact
  - 取りやすさ 3 段階方式: Level 1（自動）/ Level 2（キーワード検出＋信頼度）/ Level 3（デフォルト値＋手動上書き）
- **E. ロール・関係者指標（Phase 1 P1）**: role_match, task_ownership, decision_history, mention_context, downstream_dependency, response_recency
  - **block_resolution_power** を追加（内訳: direct_blocked_count + downstream_unblocked_count）
  - ロール推定優先順位: 体制図の明示ロール > Redmine の履歴・担当傾向 > Teams/Slack 発言スコア
- **F. Value Impact 指標（Phase 1 P1 / PdM 観点）**: customer_value_impact, business_value_impact, release_goal_impact, user_segment_impact

**Phase 1 P0 では A〜D を実装し、コアの判定フローを動かす。E, F は P1 として P0 完了後に着手する。**

### FR-04: PM Action Priority Scoring

```
PM Action Priority =
  W_impact * Impact Score +
  W_urgency * Urgency Score +
  W_decision * Decision Need Score +
  W_actor * Actor Leverage Score
```

- **デフォルト重み**: 0.40 / 0.30 / 0.20 / 0.10
- **重みは JSON 設定ファイルで調整可能**
- **Confidence Score は別軸**（PM Action Priority Score には含めない）
  - ★★★ 高確信 / ★★☆ 中確信 / ★☆☆ 低確信（要確認）

#### Scoring Policy v0.1

Phase 1 では、PM Action Priority Score を以下の暫定ルールで算出する。本ルールはデモシナリオとサンプルデータで妥当性を確認し、実装フェーズで JSON 設定により調整可能とする。

**基本方針:**
- 分類はルールベースで決定する
- 表示順は PM Action Priority Score で決定する
- Confidence は Priority Score に混ぜず、別軸で表示する
- decision_slack_days と downstream_count を重視する
- delay_days は単独では強いエスカレーション条件にしない（遅延しているだけでは相談止まり。後続影響・判断待ち・顧客影響と組み合わせて初めてエスカレーション）

**Impact Score（放置したときの影響）:**
```
Impact Score =
  2 * downstream_count +
  3 * milestone_impact +
  4 * release_impact +
  5 * customer_visible +
  4 * quality_risk +
  4 * exceeds_total_float
```

**Urgency Score（今すぐ見るべきか）:**
```
Urgency Score =
  3 * delay_days +
  2 * blocked_days +
  4 * milestone_near +
  3 * status_stagnation_days
```

**Decision Need Score（誰かの判断が必要か）:**
```
Decision Need Score =
  5 * decision_required +
  3 * option_count_detected +
  3 * ambiguity_signal +
  2 * approval_waiting_signal
```

**Actor Leverage Score（誰を動かすと解決に近いか）:**
```
Actor Leverage Score =
  4 * role_match +
  3 * task_ownership +
  3 * decision_history +
  2 * mention_context +
  2 * downstream_dependency +
  1 * response_recency +
  5 * block_resolution_power（正規化）
```

**各指標の値域:** 0〜1 に正規化した上でスコア計算する。正規化方法は実装フェーズで決定するが、min-max 正規化を基本とする。

**重み・係数の調整:** すべての係数は JSON 設定ファイルで上書き可能。デモシナリオで期待する分類結果が出るようにチューニングする。

### FR-05: Action Classifier
- **分類**: 報告 / 共有 / 相談 / エスカレーション / **保留** / **通知不要**
- **複合条件**: 優先順位付きフォールスルー（エスカレーション > 相談 > 共有 > 報告 > 保留 > 通知不要）で主分類を決定
  - 副分類は evidence / reason tags として表示
  - 主分類 = PM が取るべき主要アクション
  - 副分類 = なぜその判断になったかの補足
- **「保留」**: 情報不足で判定不能。PM に確認を促す
- **「通知不要」**: 正常 or 影響なし。Action Queue に出さない

#### 分類ルール

**報告**: 遅延あり、後続影響なし、判断待ちなし、顧客影響なし、自己解決見込みあり → PM へ報告

**共有**: 後続タスクに影響あり、判断待ちではない、関係者が作業予定を調整すれば済む → 後続担当者 + PM へ共有

**相談**: 判断待ちあり、仕様/方針/優先順位/技術判断が必要、選択肢がある → Decision Owner へ相談（Decision Options + トレードオフ付き）

**エスカレーション**: total_float 超過、マイルストーン影響あり、リリース影響あり、顧客影響あり、リカバリー不能の可能性あり → Escalation Package 付きで意思決定者へ

**保留**: Confidence が低い、情報不足 → PM に確認を促す

**通知不要**: 正常、影響なし → Action Queue に出さない

### FR-06: 時間経過による自動昇格
- 判断待ち検出時の自動昇格ルール:
  - 0〜2日: 報告（経過観察）
  - 3〜5日: 相談（推奨相談先を提示）
  - 5日超: エスカレーション候補（PM 介入推奨）
- **閾値は JSON 設定ファイルで PM が調整可能**

### FR-07: Action Router（推奨宛先決定）
- 体制図 + ロール情報から推奨相談先・共有先・エスカレーション先を決定
- **Decision Owner の明示**（PM / PO / Tech Lead / Sponsor / Customer）
- **Decision Deadline の算出**（decision_needed_by, latest_decision_date, decision_slack_days）
- Actor Leverage Score（block_resolution_power 含む）で優先順位付け

### FR-08: Message Generator
- **LLM（Amazon Bedrock）で自然な日本語文面を生成**
- エスカレーション時は「確認してください」ではなく「A案なら○○、B案なら○○。X日までに判断が必要です」の形式
- Anti-Blame Design に準拠した文面（「この確認が完了すると後続が進みます」）
- 足りない情報がある場合の確認項目も提示

### FR-09: PM Dashboard（PM ビュー）
- PM Action Queue（優先度順の一覧表示）
- 各アクションに: 優先度スコア、Confidence（★表示）、主分類 + 副分類（evidence/reason tags）
- 詰まりの 4 分類（Issue / Risk / Decision / Dependency）でフィルタ可能
- 放置した場合の影響シナリオ（機械的計算 + テキスト化）
- Decision Options + トレードオフ + 推奨案
- 誰を動かすべきか（「詰まり解消効果」順）
- 通知方針の表示（即時 / 今日中 / Daily Standup / 週次 / 通知不要）
- 送信用文面案

### FR-10: 担当者ビュー
- 担当者ドロップダウンで切り替え（認証なし）
- 自分のチケットの分類結果
- 推奨相談先・共有先
- なぜ今相談すべきかの根拠
- Teams/Slack 向け送信用文面
- 足りない情報がある場合の確認項目

### FR-11: コンテキスト付きチャット
- PM Action Queue の判定結果について質問可能
- 「なぜこのチケットがエスカレーション？」「放置するとどうなる？」「A案とB案のトレードオフは？」等
- 判定結果 JSON をコンテキストとして Bedrock に渡す（RAG 不要）
- 会話履歴はセッション内のみ（DB 保存なし）

### FR-12: Quick MCP 連携口
- Project Action Router の API を REST で公開
- Quick Desktop の MCP サーバーとして接続可能な設計
- エンドポイント例: `/api/action-queue`, `/api/classify/{issueId}`, `/api/escalation-package/{issueId}`

### FR-13: サンプルデータ生成（開発・デモ補助）

LLM を使って、デモ用・テスト用のサンプルデータを生成する補助スクリプトを用意する。

**生成対象:** issue JSON、conversation JSON、体制図 YAML、milestone JSON

**目的:**
- 4 分類（Issue / Risk / Decision / Dependency）が出るテストケースを揃える
- 報告 / 共有 / 相談 / エスカレーション / 保留 / 通知不要の分類確認に使う
- Escalation Package が生成されるケースを用意する

**位置づけ:**
- 本機能はプロダクト本体ではなく、開発・デモ補助である
- Phase 1 では手作りサンプルデータで代替可能
- 実装が重い場合は Phase 2 以降に延期する

---

## 6. 非機能要件

### NFR-01: 技術スタック
- **フロントエンド**: React（Vite SPA）on Amplify Hosting
- **バックエンド**: AWS Lambda（判定ロジック、Bedrock 呼び出し）
- **データストア**: S3（サンプルデータ格納 + 判定結果保存）
  - MVP では S3 のみで完結
  - Phase 2 以降、期間に余裕があれば DynamoDB を追加し、判定結果の履歴保存・スコア時系列比較を実現
- **AI**: Amazon Bedrock（文面生成、会話ログからの判断待ち検出）
- **インフラ**: AWS Amplify
- **言語**: 日本語のみ

### NFR-02: 認証
- **Phase 1（5/30 予選）**: 認証なし。担当者切り替えはドロップダウンで選択
- **Phase 2（6/26 決勝）**: Amplify Auth（Cognito）を導入。ログインユーザーに応じて PM ビュー / 担当者ビューを自動切り替え。デモ用ユーザー（PM 山崎、担当者 佐藤、PO/PdM 鈴木、Tech Lead 田中）を Cognito に事前登録

### NFR-03: パフォーマンス
- サンプルデータ規模で判定完了まで数秒以内
- Bedrock 呼び出し（文面生成・判断待ち検出）は非同期でも可

### NFR-04: 設定の外部化
- PM Action Priority Score の重み配分: JSON 設定ファイル
- 時間経過による自動昇格の閾値: JSON 設定ファイル
- 分類ルールの閾値: JSON 設定ファイル
- Communication Policy の通知レベル閾値: JSON 設定ファイル

### NFR-05: セキュリティ最低限（MVP）
- S3 バケット: パブリックアクセスブロック有効、IAM ポリシーで Lambda からのみ読み取り許可
- Lambda: 最小権限の IAM ロール（S3 読み取り、Bedrock InvokeModel、CloudWatch Logs 書き込みのみ）
- Bedrock: 使用モデルのみ InvokeModel を許可（ワイルドカード不可）
- Amplify Hosting: HTTPS のみ（デフォルト）
- 認証は MVP では不要だが、API Gateway を使う場合は API Key or IAM 認証を検討

### NFR-06: ログ・監視（MVP 最低限）
- Lambda のエラーログ: CloudWatch Logs に自動出力
- Bedrock 呼び出しログ: 成功/失敗/レイテンシを CloudWatch Metrics に記録
- 判定結果のデバッグログ: 開発時は詳細ログ出力、本番（決勝デモ）では ERROR レベルのみ

### NFR-07: コスト概算
- **Bedrock**: Claude 3 Haiku 想定。1 回の判定で入力 ~2K tokens、出力 ~500 tokens。20 チケット × 2 回（判断待ち検出 + 文面生成）= 40 回/実行。デモ 100 回で ~$2-5
- **Lambda**: 256MB、最大 30 秒。デモ規模では無料枠内
- **S3**: サンプルデータ数 MB。無料枠内
- **Amplify Hosting**: 無料枠内（ビルド 1000 分/月、ホスティング 5GB）
- **合計**: ハッカソン期間中 ~$10-20 程度の見込み

---

## 7. 2 段階開発プラン

### 7.1 ハッカソンスケジュール

| # | 日程 | イベント | 場所 | 必要なもの |
|---|---|---|---|---|
| 0 | **5/10** | 応募締切 | Web サイト | Web サイトからの応募 |
| 1 | **5/15** | 書類審査 結果発表 | — | 公開 Git リポジトリの URL、Inception フェーズの成果物 |
| 2 | **5/30** | 予選会 | 麻布台ヒルズ | 公開 Git リポジトリ、MVP デモとプレゼンテーション |
| 3 | **6/26** | 決勝 | AWS Summit Japan（幕張メッセ） | 公開 Git リポジトリ、AWS 上の動作するデモ、プレゼンテーション |

### 7.2 Phase 1: 予選 MVP（5/30 デモ）

**目標**: コア判定ロジックが動き、PM Action Queue が表示され、デモで価値が伝わる状態。

| # | 機能 | 優先度 | 備考 |
|---|---|---|---|
| 1 | サンプルデータ読み込み・正規化 | P0 | これがないと何も動かない |
| 2 | Context Packet 構築（4 分類含む） | P0 | |
| 3 | 指標計算（A〜D: 状態検知・影響範囲・判断待ち・リスク） | P0 | E, F は P1 |
| 4 | PM Action Priority Score 算出 | P0 | |
| 5 | Action 分類（報告/共有/相談/エスカレーション/保留/通知不要） | P0 | |
| 6 | PM Action Queue 表示（PM ダッシュボード） | P0 | |
| 7 | 根拠タグ（evidence / reason tags） | P0 | |
| 8 | 推奨宛先決定 + Decision Owner / Deadline | P1 | |
| 9 | 文面生成（Bedrock）+ Escalation Package | P1 | Bedrock 障害時は Fallback |
| 10 | 担当者ビュー（タブ切り替え） | P1 | |
| 11 | 時間経過による自動昇格 | P1 | |
| 12 | 指標計算（E: ロール・関係者、F: Value Impact） | P1 | |
| 13 | JSON 設定ファイルによる重み・閾値調整 | P2 | デフォルト値で動けば後回し可 |
| 14 | サンプルデータ（手作り or LLM 生成） | P2 | 手作りで代替可能 |

**P0（必須）**: これがないとデモが成立しない。最優先で実装。
**P1（重要）**: デモの説得力を大きく上げる。P0 完了後に着手。
**P2（あると良い）**: なくてもデモは成立する。時間があれば。

**最悪のケース**: P0 の 7 機能だけでも「サンプルデータ → 指標計算 → スコアリング → 分類 → Action Queue 表示」のコアフローはデモできる。

### 7.3 Phase 2: 決勝デモ（6/26 AWS デプロイ）

**目標**: AWS 上にデプロイ済み。Phase 1 に加え、チャット・Quick 連携・高度な機能を追加。

| # | 機能 | 対象 |
|---|---|---|
| 14 | コンテキスト付きチャット | ✅ |
| 15 | 外部連携用 REST API（Quick MCP 含む） | ✅ |
| 16 | Communication Policy の通知レベル表示 | ✅ |
| 17 | 既存チケットの品質診断・不足情報の指摘 | ✅ |
| 18 | Decision Options + トレードオフの詳細表示 | ✅ |
| 19 | AWS 上へのデプロイ（Amplify Hosting） | ✅ |
| 20 | 認証（Amplify Auth / Cognito） | ✅ |
| 21 | 判定結果の履歴保存・時系列比較（DynamoDB） | ⏳ 余裕があれば |
| 22 | Outcome Feedback Loop | ⏳ 余裕があれば |
| 23 | Stakeholder Impact Matrix | ⏳ 余裕があれば |

---

## 8. 書類審査の観点

- ビジネス Intent の明確さ
- 創造性とテーマ適合性
- Unit 分解の適切さ
- ドキュメントの品質
- aidlc-docs/ が存在し、Inception フェーズが完了していること

---

## 9. PMBOK との整合性

Project Action Router は、プロジェクトマネジメントにおけるガバナンス、スケジュール、ステークホルダー、リソース、リスク、価値提供の観点と整合するよう設計する。特に以下を支援対象とする。

- **Governance**: 判断候補の提示と人間承認（AI は判断しない）
- **Schedule**: 依存関係・遅延・後続影響の可視化、Decision Deadline
- **Stakeholders**: ステークホルダーごとの推奨アクション、Communication Policy、Anti-Blame Design
- **Resources**: block_resolution_power による解消キーパーソンの特定
- **Risk**: Issue と Risk の分離、放置シナリオ
- **Value Delivery**: Value Impact（顧客価値・事業価値・リリース価値）の可視化

MVP では JSON 設定ファイルで重み・閾値を調整可能にし、将来的にはプロジェクト特性ごとの Tailoring Profile（受託開発 / アジャイル / 保守運用 / スタートアップ）をプリセットとして用意する。

---

## 10. 入出力仕様

### 10.1 入力
1. Redmine 風 issue JSON
2. Teams 風 conversation JSON
3. 体制図 YAML（名前・ロール・担当領域・上位報告先・スキル/得意領域）
4. カレンダー/マイルストーン JSON
5. 設定 JSON（重み配分・閾値・昇格ルール・通知方針）

### 10.2 出力

**担当者向け:**
- 報告 / 共有 / 相談 / エスカレーション候補の分類
- 推奨宛先
- 推奨文面（Bedrock 生成、Anti-Blame Design 準拠）
- 根拠 + 信頼度（★表示）

**PM 向け:**
- PM Action Queue（優先度順）
- 詰まりの 4 分類（Issue / Risk / Decision / Dependency）
- 優先度スコア + Confidence（別軸★表示）
- 主分類 + 副分類（evidence/reason tags）
- Escalation Package（選択肢・推奨案・トレードオフ・判断期限）
- 放置シナリオ（機械的計算＋テキスト化）
- 解消キーパーソン（block_resolution_power 順）
- 通知方針（即時 / 今日中 / Daily Standup / 週次 / 通知不要）
- 推奨文面（Bedrock 生成）

---

## 11. エンタープライズ拡張性

### 11.1 スケーラビリティの見通し

MVP は中規模プロジェクト（10〜15人、50チケット程度）をモデルケースとしているが、成功した場合はエンタープライズ規模への展開を視野に入れている。

**変わらないもの（コアロジック）:**
- 4 分類の内部モデル（Issue / Risk / Decision / Dependency）
- 6 カテゴリの指標体系（A〜F）
- PM Action Priority Score の計算式と重み構造
- 分類ルール + Communication Policy のロジック
- Escalation Package の構造
- Anti-Blame Design の原則

**変わるもの（インフラ・データ層）:**

| 観点 | MVP（中規模） | エンタープライズ |
|---|---|---|
| チケット数 | 15〜20件 | 数千〜数万件 |
| チーム規模 | 7〜8人 | 数百人 |
| 依存グラフ | メモリ内計算 | グラフ DB or 事前計算 |
| スコア計算 | 同期（リアルタイム） | バッチ + 差分更新 |
| 体制図 | 1 ファイル（フラット） | 組織階層 + 複数 PJ 横断 |
| 分類ルール | 共通 | PJ/部門ごとにカスタマイズ（Tailoring Profile） |
| データ取得 | サンプル JSON | Jira/Redmine API + Slack/Teams API |
| 履歴管理 | なし（S3 のみ） | DynamoDB + 時系列分析 |
| Stakeholder 管理 | 体制図のみ | Stakeholder Impact Matrix |

### 11.2 チケット入力の現在地と設計判断

一部の開発現場では、仕様書・会話ログ・PR 内容から Issue / Jira チケットを半自動生成する運用が始まっている。今後も、チケット入力は人間がゼロから書くものではなく、AI が生成した構造化情報を人間が確認・補正する形に寄っていく可能性が高い。

そのため、Project Action Router はチケット作成そのものを主戦場にしない。本サービスは、作成済みのチケット・会話・体制図・マイルストーンを入力として、PM / PdM が取るべき管理アクションへ変換するレイヤーに集中する。

---

## 12. MVP 非スコープ

- 実 Redmine API 連携
- 実 Teams Graph API / Slack API 連携
- Slack/Teams への実送信
- 完全自動エスカレーション（人間承認なしの通知）
- 本格的な EVM 導入
- 完全な CPM 計算（簡易依存グラフで代替）
- 完全なロール自動推定
- 会議メモやチャットからの新規チケット自動起票
- チケット本文の完全自動生成
- 認証・ロールベースアクセス制御
- 多言語対応
- 変更管理・ベースライン管理
- 完全な Stakeholder Impact Matrix（Phase 2 以降）
- Outcome Feedback Loop（Phase 2 以降）
- Tailoring Profile プリセット（Phase 2 以降）

---

## 13. Phase 3: 実運用接続プラン（ハッカソン後）

### 目的

サンプルデータではなく、実際のプロジェクト管理ツール・コミュニケーションツールからデータを読み取り、PM Action Queue を生成する。

### 優先順位

| # | 接続対象 | 方向 | 優先度 |
|---|---|---|---|
| 1 | GitHub Issues / Jira / Redmine / Backlog | Read-only | 最優先 |
| 2 | Slack / Teams | Read-only（会話ログ取得） | 高 |
| 3 | Slack / Teams | 送信下書き連携（文面を下書きとして渡す） | 中 |
| 4 | Slack / Teams | 人間承認後の送信 | 中 |
| 5 | 認証・RBAC・監査ログ | — | 必須（実運用前提） |

### 方針

- **まず Read-only 連携を優先する** — データを読むだけなら誤操作リスクがない
- **実送信は最後にする** — 誤通知・権限漏れ・犯人探しを避ける
- **Governance Guardrail を維持** — AI は判断候補を提示するのみ。実送信は人間承認後
- **段階的に信頼を構築** — Read-only → 下書き → 承認後送信 の順で、ユーザーが AI の判定精度を確認しながら権限を広げる

---

## 14. Demo Scenario

Phase 1 の受入確認に使う代表シナリオとして、以下を定義する。

1. **レビュー待ちが後続タスクを止めているケース** — Dependency 検出、block_resolution_power、解消キーパーソンの特定
2. **仕様判断が期限超過しそうなケース** — Decision 検出、Escalation Package 生成、Decision Owner / Deadline / Options の提示
3. **軽微な遅延だが通知不要と判定するケース** — 通知抑制、「催促ゼロ = 通知を減らすことも含む」の実証

各シナリオの詳細な入力データ・期待出力は User Stories および Functional Design で定義する。

---

## 15. Adapter Strategy

Project Action Router は、外部サービス連携を Adapter として扱い、コア判定ロジックから分離する。

### MVP Adapter
- sample-issue-json-adapter
- sample-conversation-json-adapter
- sample-org-yaml-adapter
- sample-milestone-json-adapter

### Future Adapter
- redmine-read-adapter
- jira-read-adapter
- github-issues-read-adapter
- backlog-read-adapter
- slack-read-adapter
- teams-read-adapter
- slack-draft-adapter
- teams-draft-adapter

### 方針
- **Core** は Project Context / Signal / Metric / Action を扱う
- **Adapter** は外部サービス固有の認証・API 形式・レート制限を隠蔽する
- MVP では Sample Adapter のみを実装し、コアロジックの妥当性を優先する

---

## 16. Acceptance Criteria

### 機能受入基準
- サンプルデータから Action Queue が生成される
- 通知不要を除いた項目のみが PM Action Queue に表示される
- 相談・エスカレーションには Decision Owner と Decision Deadline が付く
- エスカレーションには Escalation Package が付く
- 各 Action には evidence / reason tags / confidence が付く
- Message Generator は Anti-Blame Design に準拠する
- Bedrock が失敗しても、分類・スコア・Action Queue は表示できる（Fallback Policy）

### 非機能受入基準
- サンプルデータ（20 チケット）に対する判定完了が **5 秒以内**（Bedrock 呼び出し除く）
- Bedrock 呼び出しを含む全体レスポンスが **15 秒以内**
- PM Dashboard の初期表示が **3 秒以内**
- Bedrock 障害時に Fallback が動作し、Action Queue が表示される
- S3 バケットにパブリックアクセスがないこと
- Lambda の IAM ロールが最小権限であること

---

## 17. Test Strategy

### 開発方針: コアロジックは TDD で進める

コアロジック（Metric Calculator、Scorer、Action Classifier）はテスト駆動開発で進める。テストを先に書き、Demo Scenario 3 件の期待出力を fixture として定義してからロジックを実装する。

### TDD 対象

| 対象 | テスト方針 |
|---|---|
| Metric Calculator | fixture ベースの単体テスト。サンプルデータに対する期待指標値を先に定義 |
| Scorer | 重み × 指標値の計算結果テスト。Scoring Policy v0.1 の係数に基づく期待スコア |
| Action Classifier | 境界値テスト（分類の閾値付近）。Demo Scenario 3 件の期待分類を先に定義 |
| Action Router | 体制図・ロール別の組み合わせテスト |
| Escalation Package Builder | 必須項目の存在チェック |

### TDD 対象外

| 対象 | テスト方針 |
|---|---|
| Message Generator | 禁止表現チェック + snapshot test（Bedrock 依存） |
| Decision Wait Detector（LLM） | キーワード版のみ TDD。LLM 版は手動確認 |
| PM Dashboard | Playwright による主要シナリオ確認 |
| Sample Adapter | 統合テスト（実データ読み込み確認） |

---

## 18. Fallback Policy

Bedrock 呼び出しに失敗した場合でも、PM Action Queue は表示する。

| 機能 | 通常時 | Bedrock 障害時のフォールバック |
|---|---|---|
| 判断待ち検出 | LLM（Bedrock） | キーワードベースにフォールバック |
| 文面生成 | LLM（Bedrock） | ルールベーステンプレートにフォールバック |
| Escalation Package | LLM + メトリクス | 既存メトリクスから最低限の要約を生成 |
| UI 表示 | AI 生成文面を表示 | 「AI 生成文面は未生成」と表示 |
