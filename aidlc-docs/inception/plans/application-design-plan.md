# Project Action Router — Application Design Plan

## 概要

要件定義書・ユーザーストーリーをもとに、コンポーネント設計・サービス層・Adapter Strategy・最小構成図・権限境界を定義する。

---

## 生成ステップ

- [x] Step 1: コンポーネント定義（components.md）
- [x] Step 2: コンポーネントメソッド定義（component-methods.md）
- [x] Step 3: サービス層定義（services.md）
- [x] Step 4: コンポーネント依存関係（component-dependency.md）
- [x] Step 5: 最小構成図と権限境界（infrastructure-minimum.md）
- [x] Step 6: 統合ドキュメント（application-design.md）
- [x] Step 7: レビュー・承認

---

## 設計質問

以下の質問に回答してください。各質問の `[Answer]:` タグの後に選択肢の文字を記入してください。

---

## Question 1
バックエンドの Lambda 構成はどうしますか？

A) **モノリス Lambda**: 1 つの Lambda に全判定ロジックを入れる。シンプルだがコールドスタートが重くなる可能性
B) **機能別 Lambda**: 判定エンジン / 文面生成 / チャット応答 を別 Lambda にする。独立デプロイ可能だが管理が増える
C) **2 分割**: 判定エンジン（ルールベース）と Bedrock 呼び出し（文面生成 + 判断待ち検出）の 2 つに分ける
D) Other (please describe after [Answer]: tag below)

[Answer]: C

---

## Question 2
フロントエンドからバックエンドへの呼び出し経路はどうしますか？

A) **API Gateway + Lambda**: REST API として公開。Phase 2 の外部連携 API にもそのまま使える
B) **Amplify Functions（Lambda 直接呼び出し）**: Amplify SDK 経由で Lambda を直接呼ぶ。API Gateway の設定が不要でシンプル
C) **AppSync（GraphQL）**: リアルタイム更新が必要な場合に有利。ただし MVP では過剰かも
D) Other (please describe after [Answer]: tag below)

[Answer]: D　判定エンジンはAPI,Bedrock呼び出しはSDK経由

---

## Question 3
サンプルデータの読み込みタイミングはどうしますか？

A) **起動時に全データ読み込み**: Lambda のコールドスタート時に S3 から全データを読み込み、メモリに保持。シンプルだがコールドスタートが遅くなる
B) **リクエスト時に都度読み込み**: 毎回 S3 から読み込む。コールドスタートは速いが、毎回 I/O が発生
C) **初回リクエスト時に読み込み + キャッシュ**: 初回だけ S3 から読み込み、Lambda のメモリにキャッシュ。2 回目以降は高速
D) Other (please describe after [Answer]: tag below)

[Answer]: A

---

---

## 追加質問（回答を踏まえて）

Q2 の回答「判定エンジンは API、Bedrock 呼び出しは SDK 経由」について確認です。

## Question 4
Q1（2 分割）と Q2 を組み合わせると以下の構成になりますが、合っていますか？

```
Lambda A: 判定エンジン（ルールベース）
  呼び出し経路: API Gateway + Lambda
  理由: Phase 2 で外部連携 API としてそのまま公開可能

Lambda B: Bedrock 呼び出し（文面生成 + 判断待ち検出）
  呼び出し経路: Amplify Functions（SDK 直接呼び出し）
  理由: 内部処理。外部に公開する必要がない
```

A) この構成で合っている
B) 逆（判定エンジンが SDK、Bedrock が API）
C) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## Question 5
Phase 2 で Cognito を入れる場合、API Gateway の認証はどうしますか？

A) **Cognito Authorizer**: API Gateway に Cognito User Pool Authorizer を設定。ログインユーザーの JWT トークンで認証
B) **IAM Authorizer**: Cognito の認証情報から IAM 一時クレデンシャルを取得し、IAM 認証で API Gateway を呼ぶ
C) **API Key のみ**: Phase 2 でも API Key で十分。Cognito はフロントエンドのログインのみに使う
D) Other (please describe after [Answer]: tag below)

[Answer]: C

---
