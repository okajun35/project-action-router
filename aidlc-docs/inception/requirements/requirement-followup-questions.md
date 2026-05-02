# Project Action Router - 追加質問（指標設計・アーキテクチャ深掘り）

先ほどの回答と指標設計の議論を踏まえた追加質問です。
各質問の `[Answer]:` タグの後に選択肢の文字を記入してください。

---

## ── スコアリングエンジン設計 ──

## Question 14
Confidence Score の扱いについて、先ほど「重み付けに入れず別軸にすべき」と提案しました。この方針で進めますか？

A) はい — Confidence は別軸（★表示）にして、PM Action Priority Score には含めない
B) いいえ — Confidence も PM Action Priority Score に含める（元の設計通り）
C) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## Question 15
PM Action Priority Score の重み配分について。Confidence を外した場合の提案は以下ですが、調整しますか？

```
0.40 * Impact + 0.30 * Urgency + 0.20 * Decision Need + 0.10 * Actor Leverage
```

A) この配分で進める
B) Impact と Urgency を均等にしたい（0.35 / 0.35 / 0.20 / 0.10）
C) Decision Need をもっと重くしたい（0.35 / 0.25 / 0.30 / 0.10）
D) 重みは設定画面で PM が調整可能にしたい（デフォルト値は A の配分）
E) Other (please describe after [Answer]: tag below)

[Answer]: E　設定可能にしたいが画面だと手数がかかるのでjsonで読み込ませる

---

## Question 16
分類ルールの「複合条件」について。1つのチケットが複数分類に該当する場合の扱いは？

A) 優先順位付きフォールスルー（エスカレーション > 相談 > 共有 > 報告）で主分類を決定し、副分類も表示
B) 最も深刻な分類のみ表示（シンプルに）
C) すべての該当分類を並列表示し、PM が選択
D) Other (please describe after [Answer]: tag below)

[Answer]: D  A　に要素を足したい　優先順位付きフォールスルーで主分類を決定する。
優先順位は以下とする。エスカレーション > 相談 > 共有 > 報告　ただし、該当した副分類も evidence / reason tags として表示する。
主分類はPMが取るべき主要アクションを示し、副分類はなぜその判断になったかを補足する。

---

## Question 17
判断待ちの「時間経過による自動昇格」を入れますか？

```
0-2日: 報告（経過観察）
3-5日: 相談（推奨相談先を提示）
5日超: エスカレーション候補（PM介入推奨）
```

A) はい — 上記の閾値で自動昇格を入れる
B) はい — ただし閾値は PM が設定画面で調整可能にする
C) いいえ — 時間経過は Decision Need Score に反映するだけで、自動昇格はしない
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---

## Question 18
Actor Leverage Score に「block_resolution_power」を追加する提案をしました。concurrent_blocking は独立指標ではなく block_resolution_power の内訳（direct_blocked_count + downstream_unblocked_count）として持ちます。この方針で進めますか？

A) はい — block_resolution_power を追加し、内訳として direct_blocked_count / downstream_unblocked_count を持つ
B) いいえ — 元の指標のみで十分（block_resolution_power は追加しない）
C) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## Question 19
取りやすさが低い指標（customer_visible, quality_risk 等）の MVP での扱いは？

A) 3段階方式（Level 1: 自動 / Level 2: キーワード検出+信頼度 / Level 3: デフォルト値+手動上書き）
B) 取りやすさ 3 以下はすべてデフォルト値 + PM 手動入力
C) 取りやすさ 3 以下は MVP では除外し、スコア計算から外す
D) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## ── LLM 利用範囲 ──

## Question 20
LLM（Bedrock）の利用箇所を確認します。回答を踏まえると以下の整理になりますが、合っていますか？

```
LLM を使う箇所：
  ① 文面生成（Teams/Slack 向けメッセージ）— Q7 で A を選択
  ② 会話ログからの判断待ち検出（キーワードだけでは拾えないニュアンス）

LLM を使わない箇所：
  ③ スコアリング（ルールベース＋数値計算）
  ④ 分類判定（ルール＋閾値）
  ⑤ 放置影響シナリオ（機械的計算＋テキスト化）— Q10 で B を選択
  ⑥ 推奨宛先決定（体制図＋ロールマッチング）
```

A) この整理で合っている
B) ②もキーワードベースのみにして、LLM は文面生成だけにしたい
C) ⑤も LLM で自然言語化したい（Q10 の回答を変更）
D) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## ── Amazon Quick との関係性 ──

## Question 21
Quick の調査結果を踏まえた選択肢です。Quick Desktop はプレビュー版ですが、MCP サーバー接続・スケジュールエージェント・REST API 連携が利用可能です。Quick Web では Apps（自然言語でWebアプリ生成）、100+のAction Connector（Jira, Slack等）、カスタムチャットエージェント、Quick Automate が利用可能です。

Project Action Router と Quick の関係をどうしますか？

A) Amplify で独立アプリとして構築。Quick Desktop の MCP サーバーとして Project Action Router の API を公開し、Quick のスケジュールエージェントから定期呼び出しできる設計にする（独立 + Quick 連携口）
B) Quick Apps で Project Action Router の UI を構築し、バックエンドのみ Amplify/Lambda で作る（Quick 上に構築）
C) Amplify で独立アプリとして構築。Quick との連携は Phase 2 以降で検討。デモでは差別化を口頭説明
D) Quick のカスタムチャットエージェント + Action Connector として構築し、Amplify は使わない
E) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## ── UI・UX 設計 ──

## Question 22
ダッシュボード＋チャットの UI について。チャット部分はどのレベルを想定しますか？

A) シンプルなチャット UI（テキスト入力 → Bedrock で応答生成）
B) PM Action Queue の内容について質問できるコンテキスト付きチャット（「このチケットの詳細は？」「なぜエスカレーション？」）
C) チャットは MVP では省略し、ダッシュボードのみ。チャットは Phase 2 で追加
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---

## Question 23
担当者向け画面と PM 向け画面は分けますか？

A) 同一画面でタブ切り替え（「担当者ビュー」「PM ビュー」）
B) 完全に別画面（URL が異なる）
C) PM 画面のみ作成。担当者向けは PM 画面から文面をコピーして送る運用
D) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## ── データ設計 ──

## Question 24
S3 + DynamoDB の使い分けについて。以下の整理で合っていますか？

```
S3: サンプルデータ格納（issue JSON, conversation JSON, 体制図 YAML, カレンダー JSON）
DynamoDB: 判定結果の保存（PM Action Queue, 分類結果, スコア履歴）
```

A) この使い分けで合っている
B) DynamoDB にサンプルデータも入れたい（S3 は不要）
C) S3 のみで十分（DynamoDB は MVP では不要、判定結果はフロントで保持）
D) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## Question 25
サンプルデータの生成方法は？

A) 手動で作成（リアルなプロジェクトを模したサンプル）
B) LLM でサンプルデータを自動生成するスクリプトを作る
C) 両方（ベースは手動、バリエーションは LLM 生成）
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---
