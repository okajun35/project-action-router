# Unit 1: Core Engine — ビジネスルール

## BR-01: データ補完ルール

| 条件 | アクション | Confidence への影響 |
|---|---|---|
| due_date が null | due_date_missing = true, delay_days = 0 | → low |
| assignee が null | assignee_missing = true | → low |
| status_changed_at が null | created_at で代替 | なし |
| blocked_since が null | blocked_days = 0 | なし |
| dependencies が空 | downstream_count = 0 | なし |
| comments が空 | 判断待ち検出不可 | → low |
| JSON パースエラー | エラーで停止 | — |

## BR-02: 循環依存ルール

| 条件 | アクション |
|---|---|
| 循環依存を検出 | 循環に含まれるチケットの downstream_count = -1, downstream_depth = -1 |
| 正規化時に -1 | 0.5（中間値）として扱う |
| Confidence | → low |
| 警告ログ | 「循環依存検出: #101 → #102 → #101」 |

## BR-03: 正規化ルール

| 指標 | 固定上限（max） | 0 の意味 | 1 の意味 |
|---|---|---|---|
| delay_days | 30 | 遅延なし | 30日以上遅延 |
| stagnation_days | 14 | 今日更新された | 14日以上放置 |
| blocked_days | 14 | ブロックなし | 14日以上ブロック |
| decision_age_days | 14 | 判断待ちなし | 14日以上判断待ち |
| downstream_count | 10 | 後続なし | 10件以上の後続 |
| downstream_depth | 5 | 後続なし | 5段以上の連鎖 |

```
normalize(value, max) = min(1.0, max(0.0, value / max))
```

上限を超えた値は 1.0 にクリップ。

## BR-04: 分類の優先順位

```
エスカレーション > 相談 > 共有 > 報告 > 保留 > 通知不要
```

1 つのチケットが複数の分類条件にマッチした場合、最も深刻な分類が主分類になる。それ以外は副分類（secondary_classifications）として保持。

## BR-05: エスカレーション条件

以下のいずれかを満たす場合にエスカレーション:

| # | 条件 | 根拠 |
|---|---|---|
| 1 | total_float <= 0 | クリティカルパス上で余裕なし |
| 2 | milestone_days_left <= 3 AND delay_days > 0 | マイルストーン直前で遅延 |
| 3 | release_impact AND delay_days > 3 | リリース影響 + 遅延 |
| 4 | customer_visible >= 0.8 | 顧客影響が高い |
| 5 | decision_age_days > 5 AND decision_required | 判断待ちが長期化 |

**重要**: delay_days 単独ではエスカレーションにしない（Scoring Policy v0.1）。

## BR-06: 相談条件

| # | 条件 |
|---|---|
| 1 | decision_required AND decision_age_days > 2 |
| 2 | option_count_detected >= 2（A案/B案がある） |
| 3 | ambiguity_signal AND stagnation_days > 3 |

## BR-07: 共有条件

| # | 条件 |
|---|---|
| 1 | downstream_count > 0 AND delay_days > 0 AND NOT decision_required |
| 2 | blocked_days > 0 AND downstream_count > 0 |

## BR-08: 報告条件

| # | 条件 |
|---|---|
| 1 | delay_days > 0 AND downstream_count == 0 AND NOT decision_required |
| 2 | stagnation_days > 5 AND NOT decision_required |

## BR-09: 保留条件

| # | 条件 |
|---|---|
| 1 | confidence == "low" |
| 2 | due_date_missing AND assignee_missing AND comments.length == 0 |

## BR-10: 通知不要条件

上記 BR-05〜BR-09 のいずれにも該当しない場合。

## BR-11: Confidence 算出ルール

| 条件 | Confidence |
|---|---|
| 5 項目中 4 以上が true | high（★★★） |
| 5 項目中 2〜3 が true | medium（★★☆） |
| 5 項目中 0〜1 が true | low（★☆☆） |

5 項目:
1. due_date が存在する
2. assignee が存在する
3. 循環依存に含まれない
4. DecisionSignal の confidence が "low" でない
5. comments が 1 件以上ある

## BR-12: Anti-Blame Design ルール

- 出力に個人名を「原因者」として表示しない
- 「解消キーパーソン」として表示する（P1a で実装）
- reason_tags に「○○が遅れている」ではなく「○○の確認が完了すると後続が進む」と記載
- P0 では reason_tags にメトリクス値のみ記載（「遅延5日」「後続3件」等）

## BR-13: 基準日ルール

- すべての日数計算は Config.reference_date を「今日」として使用する
- reference_date が設定 JSON にない場合はシステム日時を使用する
- reference_date はデモ時に自由に変更可能
