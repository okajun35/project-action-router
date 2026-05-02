# Project Action Router — ユーザーストーリー

## 凡例

- **Phase**: P0（必須）/ P1（重要）/ P2（あると良い）/ Phase 2
- **ペルソナ**: [PM 山崎] / [担当者 佐藤] / [PO/PdM 鈴木] / [Tech Lead 田中] / [一般メンバー 山田] / [優秀メンバー 高橋] / [状況が見えにくいメンバー 中村] / [System]
- **Demo**: 🎯 = Demo Scenario 対応

---

## US-01: サンプルデータの読み込みと正規化

**Phase**: P0 | **ペルソナ**: [System] | **FR**: FR-01

> Project Action Router として、Redmine 風 issue JSON・Teams 風 conversation JSON・体制図 YAML・マイルストーン JSON を読み込み、正規化された Context Packet を生成できる。

**Acceptance Criteria:**
- [ ] 4 種類のサンプルデータ（issue, conversation, org, milestone）を読み込める
- [ ] 欠損だが推定可能なフィールドはデフォルト値で補完し、警告ログを出力する（Confidence を下げる）
- [ ] 欠損で推定不可能なチケットは Context Packet から除外し、警告ログを出力する
- [ ] ファイル自体が壊れている場合（JSON パースエラー等）はエラーで停止する
- [ ] 正規化された Context Packet JSON が生成される
- [ ] Adapter 経由で読み込み、コアロジックはデータソースに依存しない

---

## US-02: 依存グラフの構築と影響範囲計算

**Phase**: P0 | **ペルソナ**: [System] | **FR**: FR-02, FR-03(B)

> Project Action Router として、チケット間の依存関係から依存グラフを構築し、downstream_count・downstream_depth・free_float・total_float・critical_path_flag を計算できる。

**Acceptance Criteria:**
- [ ] 隣接リスト（edges 配列）から依存グラフが構築される
- [ ] BFS/DFS で downstream_count、downstream_depth が正しく計算される
- [ ] total_float が 0 以下のチケットに critical_path_flag が付く
- [ ] 循環依存がある場合にエラーではなく警告を出す

---

## US-03: 状態検知指標の計算

**Phase**: P0 | **ペルソナ**: [System] | **FR**: FR-03(A)

> Project Action Router として、各チケットの delay_days・status_stagnation_days・blocked_days・last_updated_days・due_date_missing・assignee_missing を計算できる。

**Acceptance Criteria:**
- [ ] 期限と現在日時から delay_days が正しく計算される
- [ ] ステータス変更履歴から status_stagnation_days が計算される
- [ ] due_date_missing / assignee_missing が boolean で判定される

---

## US-04: 判断待ち検出

**Phase**: P0（キーワード）/ P1a（Bedrock 補強） | **ペルソナ**: [System] | **FR**: FR-03(C)

> Project Action Router として、チケットコメントと会話ログから判断待ち・相談必要性を検出できる。

**Acceptance Criteria（P0）:**
- [ ] キーワードベース検出（確認待ち、判断待ち、A案/B案 等）が動作する
- [ ] decision_required, decision_age_days, option_count_detected が算出される
- [ ] Bedrock 障害時にフォールバックする構造が用意されている

**Acceptance Criteria（P1a で追加）:**
- [ ] LLM（Bedrock）による判断待ち検出が動作し、キーワードでは拾えないニュアンスを検出する

---

## US-05: PM Action Priority Score の算出

**Phase**: P0 | **ペルソナ**: [System] | **FR**: FR-04

> Project Action Router として、Impact Score・Urgency Score・Decision Need Score・Actor Leverage Score を算出し、PM Action Priority Score を計算できる。

**Acceptance Criteria:**
- [ ] 4 つのサブスコアが Scoring Policy v0.1 に従って計算される
- [ ] 重みはデフォルト値（0.40/0.30/0.20/0.10）で動作する
- [ ] Confidence Score が別軸（★表示用）で算出される
- [ ] JSON 設定ファイルで重みを上書きできる（P2）

---

## US-06: 詰まりの分類判定

**Phase**: P0 | **ペルソナ**: [System] | **FR**: FR-05 | 🎯 Demo Scenario 1, 2, 3

> Project Action Router として、各チケットを 報告 / 共有 / 相談 / エスカレーション / 保留 / 通知不要 に分類し、主分類と副分類（evidence/reason tags）を付与できる。

**Acceptance Criteria:**
- [ ] 優先順位付きフォールスルー（エスカレーション > 相談 > 共有 > 報告 > 保留 > 通知不要）で主分類が決定される
- [ ] 副分類が evidence / reason tags として付与される
- [ ] 通知不要のチケットは Action Queue に出ない（🎯 Demo 3）
- [ ] 4 分類（Issue / Risk / Decision / Dependency）が内部モデルとして分離されている

---

## US-07: PM Action Queue の表示

**Phase**: P0 | **ペルソナ**: [PM 山崎] | **FR**: FR-09 | 🎯 Demo Scenario 1, 2

> PM 山崎として、PM Action Queue に優先度順でアクションが並び、各アクションの分類・スコア・Confidence・根拠を一覧で確認できる。

**Acceptance Criteria:**
- [ ] Action Queue が PM Action Priority Score の降順で表示される
- [ ] 各アクションに主分類 + 副分類（evidence/reason tags）が表示される
- [ ] Confidence が ★★★ / ★★☆ / ★☆☆ で表示される
- [ ] 詰まりの 4 分類（Issue / Risk / Decision / Dependency）でフィルタできる
- [ ] 通知不要のアクションは表示されない

---

## US-08: 推奨宛先と Decision Owner の表示

**Phase**: P1a | **ペルソナ**: [PM 山崎] | **FR**: FR-07 | 🎯 Demo Scenario 1, 2

> PM 山崎として、各アクションの推奨宛先・Decision Owner・Decision Deadline を確認し、誰を動かすべきかがわかる。

**Acceptance Criteria:**
- [ ] 推奨宛先が体制図 + ロール情報から決定される
- [ ] Decision Owner（PM / PO / Tech Lead / Sponsor / Customer）が明示される
- [ ] Decision Deadline（decision_needed_by, decision_slack_days）が表示される
- [ ] 解消キーパーソンが「詰まり解消効果」順で表示される（🎯 Demo 1）

---

## US-09: Escalation Package の表示

**Phase**: P1a | **ペルソナ**: [PM 山崎, PO/PdM 鈴木] | **FR**: FR-05, FR-07 | 🎯 Demo Scenario 2

> PM 山崎 / PO 鈴木として、エスカレーション候補の Escalation Package（何が起きているか・何に影響するか・いつまでに決めるか・選択肢・推奨案・放置シナリオ）を確認できる。

**Acceptance Criteria:**
- [ ] Escalation Package の 7 項目がすべて表示される
- [ ] Decision Options に A案/B案 + pros/cons + recommended フラグが表示される
- [ ] 「判断しない場合どうなるか」（放置シナリオ）が表示される
- [ ] 「確認してください」ではなく「A/B どちらを採るか決めてください」の形式（🎯 Demo 2）

---

## US-10: 文面生成

**Phase**: P1a | **ペルソナ**: [PM 山崎, 担当者 佐藤] | **FR**: FR-08

> PM 山崎 / 担当者 佐藤として、推奨宛先に送る文面（Teams/Slack 向け）が自動生成され、コピーして使える。

**Acceptance Criteria:**
- [ ] Bedrock で自然な日本語文面が生成される
- [ ] Anti-Blame Design に準拠（「この確認が完了すると後続が進みます」形式）
- [ ] Bedrock 障害時はルールベーステンプレートにフォールバックする
- [ ] 足りない情報がある場合の確認項目が提示される

---

## US-11: 担当者ビュー

**Phase**: P1b | **ペルソナ**: [担当者 佐藤] | **FR**: FR-10

> 担当者 佐藤として、担当者ビューに切り替え、自分のチケットの分類結果・推奨相談先・送信用文面を確認できる。

**Acceptance Criteria:**
- [ ] PM ビューとタブ切り替えで遷移できる
- [ ] 担当者ドロップダウンで担当者を選択できる（認証なし）
- [ ] 自分のチケットの分類結果（報告/共有/相談/エスカレーション）が表示される
- [ ] 推奨相談先と送信用文面が表示される

---

## US-12: 時間経過による自動昇格

**Phase**: P1b | **ペルソナ**: [System] | **FR**: FR-06

> Project Action Router として、判断待ちの経過日数に応じて分類を自動昇格（報告→相談→エスカレーション候補）できる。

**Acceptance Criteria:**
- [ ] 0〜2日: 報告、3〜5日: 相談、5日超: エスカレーション候補 のルールが動作する
- [ ] 閾値が JSON 設定ファイルで調整可能
- [ ] 昇格時に reason tags に「時間経過による昇格」が付与される

---

## US-13: ロール・関係者指標と Value Impact

**Phase**: P1c | **ペルソナ**: [System] | **FR**: FR-03(E, F)

> Project Action Router として、ロール・関係者指標（block_resolution_power 含む）と Value Impact 指標を計算できる。

**Acceptance Criteria:**
- [ ] block_resolution_power が direct_blocked_count + downstream_unblocked_count の内訳で算出される
- [ ] ロール推定が体制図 > 履歴 > 発言スコアの優先順位で動作する
- [ ] customer_value_impact, business_value_impact, release_goal_impact が算出される

---

## US-14: Validation Story — メンバータイプ別の通知抑制・要確認判定

**Phase**: P1c | **ペルソナ**: [一般メンバー 山田, 優秀メンバー 高橋, 状況が見えにくいメンバー 中村] | **FR**: FR-05 | 🎯 Demo Scenario 3

> メンバータイプ別（普通・優秀・状況が見えにくい）に対して、Project Action Router が適切に振る舞えることを検証する。

**Acceptance Criteria:**
- [ ] 山田（普通）: 正常なチケットは「通知不要」に分類され、Action Queue に出ない
- [ ] 高橋（優秀）: データ品質が高いチケットは Confidence ★★★ で判定される。高橋が自分で対応済みの件に重複通知が出ない
- [ ] 中村（状況が見えにくい）: status_stagnation_days が高い・last_updated_days が大きいチケットが「保留」または「報告」として PM Action Queue に浮上する（Confidence ★☆☆、PM 要確認）
- [ ] 中村のケースで Anti-Blame Design が守られる（「中村が遅れている」ではなく「このチケットの確認が完了すると後続が進みます」）
- [ ] 解消キーパーソンに指名された場合、何をすべきかが担当者ビューに表示される

---

## US-15: コンテキスト付きチャット

**Phase**: Phase 2 | **ペルソナ**: [PM 山崎] | **FR**: FR-11

> PM 山崎として、Action Queue の判定結果についてチャットで質問し、根拠を対話的に掘り下げられる。

**Acceptance Criteria:**
- [ ] 「なぜこのチケットがエスカレーション？」に判定根拠を回答できる
- [ ] 「A案とB案のトレードオフは？」に Decision Options の詳細を回答できる
- [ ] 判定結果 JSON をコンテキストとして Bedrock に渡す（RAG 不要）
- [ ] 会話履歴はセッション内のみ

---

## US-16: 外部連携用 REST API

**Phase**: Phase 2 | **ペルソナ**: [System] | **FR**: FR-12

> Project Action Router として、外部クライアントから Action Queue・分類結果・Escalation Package を取得できる REST API を提供する。

**Acceptance Criteria:**
- [ ] `/api/action-queue` で Action Queue を取得できる
- [ ] `/api/classify/{issueId}` で個別チケットの分類結果を取得できる
- [ ] `/api/escalation-package/{issueId}` で Escalation Package を取得できる
- [ ] Quick MCP、Slack Bot、Teams Bot、CI/CD パイプライン等、任意のクライアントから利用可能

---

## ストーリーと FR の対応マッピング

| FR | ストーリー | Phase |
|---|---|---|
| FR-01 | US-01 | P0 |
| FR-02 | US-01, US-02 | P0 |
| FR-03(A) | US-03 | P0 |
| FR-03(B) | US-02 | P0 |
| FR-03(C) | US-04 | P0（キーワード）/ P1a（Bedrock） |
| FR-03(D) | US-03（Level 3 指標） | P0 |
| FR-03(E) | US-13 | P1c |
| FR-03(F) | US-13 | P1c |
| FR-04 | US-05 | P0 |
| FR-05 | US-06, US-14 | P0 / P1c |
| FR-06 | US-12 | P1b |
| FR-07 | US-08, US-09 | P1a |
| FR-08 | US-10 | P1a |
| FR-09 | US-07 | P0 |
| FR-10 | US-11 | P1b |
| FR-11 | US-15 | Phase 2 |
| FR-12 | US-16 | Phase 2 |
| FR-13 | （開発・デモ補助、ストーリー対象外） | — |

## ストーリーと Demo Scenario の対応マッピング

| Demo Scenario | 対応ストーリー | 確認ポイント |
|---|---|---|
| 🎯 1: レビュー待ちブロック | US-06, US-07, US-08 | Dependency 検出、block_resolution_power、解消キーパーソン |
| 🎯 2: 仕様判断期限超過 | US-06, US-07, US-09 | Decision 検出、Escalation Package、Decision Options |
| 🎯 3: 通知不要 | US-06, US-14 | 通知抑制、Action Queue に出ない |
