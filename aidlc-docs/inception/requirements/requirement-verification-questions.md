# Project Action Router - 要件確認質問

以下の質問に回答してください。各質問の `[Answer]:` タグの後に選択肢の文字を記入してください。
選択肢に合うものがない場合は、最後の選択肢（Other）を選び、説明を追記してください。

---

## Question 1
AWS Amplify をベースにするとのことですが、フロントエンドのフレームワークはどれを想定していますか？

A) React (Next.js on Amplify Hosting)
B) React (Vite SPA on Amplify Hosting)
C) Vue.js
D) Angular
E) Other (please describe after [Answer]: tag below)

[Answer]: B

---

## Question 2
バックエンドの AI 判定ロジック（遅延検出、エスカレーション判定など）はどこで実行しますか？

A) Amazon Bedrock (Claude / Nova) を Lambda から呼び出す
B) Amazon Bedrock のみ（Lambda なしで直接 Amplify から呼び出す）
C) OpenAI API を使用
D) ルールベースのみ（LLM を使わない）
E) Other (please describe after [Answer]: tag below)

[Answer]: E 会話したとおり　ルールベース＋数値計算が基本

---

## Question 3
Amazon Quick との関係性について、MVP でどのレベルまで考慮しますか？

A) 差別化の明確化のみ（ドキュメント・デモ説明レベル）。Quick との実連携はしない
B) Quick のカスタムエージェントとして Project Action Router を組み込む設計を検討する
C) Quick の Apps 機能で Project Action Router の UI を構築する
D) Quick は完全に別物として扱い、独立したアプリとして構築する
E) Other (please describe after [Answer]: tag below)

[Answer]: E Quickがどこまでできるかわからないので不明

---

## Question 4
認証・ユーザー管理はどうしますか？

A) Amazon Cognito（Amplify Auth）でシンプルなログイン
B) IAM Identity Center 連携（エンタープライズ SSO）
C) MVP では認証なし（デモ用にハードコードされたユーザー）
D) Other (please describe after [Answer]: tag below)

[Answer]: C

---

## Question 5
データストアはどれを使いますか？

A) DynamoDB（Amplify Data / AppSync 経由）
B) Aurora Serverless (PostgreSQL)
C) S3 + DynamoDB の組み合わせ（S3 にサンプルデータ JSON、DynamoDB にメタデータ）
D) MVP ではデータストアなし（フロントエンドでサンプル JSON を直接読み込む）
E) Other (please describe after [Answer]: tag below)

[Answer]: C

---

## Question 6
PM Action Queue（PM向けアクション一覧）の表示形式はどのようなイメージですか？

A) ダッシュボード形式（優先度スコア・影響度をカード/テーブルで一覧表示）
B) チャット形式（AI と対話しながらアクションを確認）
C) 両方（ダッシュボード＋チャット）
D) Other (please describe after [Answer]: tag below)

[Answer]: C

---

## Question 7
担当者向けの「推奨文面生成」（Teams/Slack 向けメッセージ）は、どの程度の品質を MVP で求めますか？

A) LLM で自然な日本語文面を生成（Bedrock 利用）
B) テンプレートベース（変数埋め込み型の定型文）
C) LLM 生成 + テンプレートのハイブリッド（重要度に応じて使い分け）
D) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## Question 8
ハッカソンのデモシナリオとして、どのような規模のサンプルプロジェクトを想定しますか？

A) 小規模（5人チーム、20チケット程度）
B) 中規模（10-15人チーム、50チケット程度）
C) 大規模（30人以上、100チケット以上）
D) 複数規模を用意して比較デモ
E) Other (please describe after [Answer]: tag below)

[Answer]: E　A、Bあたりをターゲットにして決めたる

---

## Question 9
体制図（ロール情報）の YAML には、どのレベルの情報を含めますか？

A) 名前・ロール・担当領域のみ
B) 名前・ロール・担当領域 + 上位報告先（エスカレーションパス）
C) 名前・ロール・担当領域 + 上位報告先 + スキル・得意領域
D) Other (please describe after [Answer]: tag below)

[Answer]: C

---

## Question 10
「放置した場合の影響シナリオ」の生成方法はどうしますか？

A) LLM にチケット依存関係とマイルストーンを渡して自然言語で影響を推論させる
B) 依存関係グラフから機械的に後続タスク遅延を計算し、テキスト化する
C) 両方の組み合わせ（機械的計算 + LLM による説明文生成）
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---

## Question 11
多言語対応は必要ですか？

A) 日本語のみ
B) 日本語 + 英語
C) UI は英語、生成文面は日本語
D) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## Question 12: Security Extensions
このプロジェクトにセキュリティ拡張ルールを適用しますか？

A) はい — すべてのセキュリティルールをブロッキング制約として適用（本番グレードのアプリケーション向け推奨）
B) いいえ — セキュリティルールをスキップ（PoC、プロトタイプ、実験的プロジェクト向け）
C) Other (please describe after [Answer]: tag below)

[Answer]: B

---

## Question 13: Property-Based Testing Extension
このプロジェクトにプロパティベーステスト（PBT）ルールを適用しますか？

A) はい — すべての PBT ルールをブロッキング制約として適用
B) 部分的 — 純粋関数とシリアライゼーションのラウンドトリップのみに PBT ルールを適用
C) いいえ — PBT ルールをスキップ（シンプルな CRUD アプリ、UI のみのプロジェクト向け）
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---
