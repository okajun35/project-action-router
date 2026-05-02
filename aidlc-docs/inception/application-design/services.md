# Project Action Router — サービス層定義

## サービス構成

### Service 1: Judgment Engine Service（Lambda A）

**呼び出し経路**: API Gateway + Lambda
**責務**: サンプルデータの読み込みから分類・スコアリング・ルーティングまでのコアフロー全体をオーケストレーション

```
オーケストレーションフロー:
  1. Config Loader → 設定読み込み
  2. Sample Adapter Layer → データ読み込み・正規化
  3. Decision Wait Detector（キーワードベース）→ 判断待ち検出
  4. Context Packet Builder → 統合・依存グラフ構築・4分類
  5. Metric Calculator → 指標計算（A〜F）
  6. Scorer → PM Action Priority Score 算出
  7. Action Classifier → 分類判定
  8. Action Router → 推奨宛先・Decision Owner・Deadline
  9. Escalation Package Builder → エスカレーション候補のパッケージ構築
  10. レスポンス返却（ActionQueue JSON）
```

**含むコンポーネント**: C1, C2, C3, C4, C5, C6, C7, C9（キーワード）, C13

**エンドポイント（API Gateway）**:
- `GET /api/action-queue` — Action Queue 全体を取得
- `GET /api/action-queue/{issueId}` — 個別チケットの詳細
- `GET /api/escalation-package/{issueId}` — Escalation Package

**データ読み込み**: 起動時（コールドスタート時）に S3 から全サンプルデータを読み込み、メモリに保持

---

### Service 2: AI Generation Service（Lambda B）

**呼び出し経路**: Amplify Functions（SDK 直接呼び出し）
**責務**: Bedrock を使った文面生成・判断待ち検出（LLM 補強）・チャット応答

```
提供機能:
  1. Message Generator → 文面生成（Anti-Blame Design 準拠）
  2. Decision Wait Detector（LLM）→ 判断待ち検出の Bedrock 補強
  3. Chat Responder（Phase 2）→ コンテキスト付きチャット応答
```

**含むコンポーネント**: C8, C9（LLM）, C12（バックエンド部分）

**Fallback**: Bedrock 障害時は Lambda A のキーワードベース検出 + テンプレート文面で代替

---

### Service 3: Frontend Application（React Vite SPA）

**ホスティング**: Amplify Hosting
**責務**: PM Dashboard、担当者ビュー、チャットインターフェースの表示

```
呼び出しパターン:
  フロントエンド → API Gateway → Lambda A（判定エンジン）
  フロントエンド → Amplify Functions SDK → Lambda B（文面生成・チャット）
```

**含むコンポーネント**: C10, C11, C12（UI 部分）

---

## サービス間の通信パターン

```
┌─────────────────────────────────────────────────────┐
│  Frontend (React Vite SPA on Amplify Hosting)       │
│  C10: PM Dashboard  C11: Member View  C12: Chat     │
└──────────┬──────────────────────┬────────────────────┘
           │ API Gateway          │ Amplify Functions SDK
           │ (REST)               │ (直接呼び出し)
           v                      v
┌─────────────────────┐  ┌─────────────────────────┐
│  Lambda A            │  │  Lambda B                │
│  Judgment Engine     │  │  AI Generation           │
│                      │  │                          │
│  C1: Adapter Layer   │  │  C8: Message Generator   │
│  C2: Context Builder │  │  C9: Decision Detector   │
│  C3: Metric Calc     │  │      (LLM)               │
│  C4: Scorer          │  │  C12: Chat Responder     │
│  C5: Classifier      │  │      (Phase 2)           │
│  C6: Action Router   │  │                          │
│  C7: Escalation Pkg  │  │  → Amazon Bedrock        │
│  C9: Decision Detect │  │                          │
│      (Keyword)       │  └─────────────────────────┘
│  C13: Config Loader  │
│                      │
│  → Amazon S3         │
└─────────────────────┘
```

---

## ADR: Lambda 2 分割の判断根拠

**判断**: 判定エンジン（Lambda A）と Bedrock 呼び出し（Lambda B）を分離する

**根拠**:
1. **独立デプロイ**: 判定ロジックの変更と Bedrock プロンプトの変更を独立してデプロイできる
2. **Fallback の明確化**: Lambda B が障害でも Lambda A は動作する。Action Queue は表示できる
3. **コスト最適化**: Lambda A はルールベースで軽量（128-256MB）。Lambda B は Bedrock 呼び出しで重い（256-512MB + タイムアウト長め）
4. **外部連携**: Lambda A は API Gateway 経由で外部公開可能。Lambda B は内部処理のみ

**トレードオフ**:
- Lambda 2 つの管理が必要（1 つより複雑）
- Lambda A → Lambda B の呼び出しが必要な場合（判断待ち検出の LLM 補強）、Lambda 間通信が発生

**代替案**: モノリス Lambda（A 案）は管理がシンプルだが、Bedrock 障害時に全体が影響を受ける。機能別 Lambda（B 案）は 3 つ以上になり管理が過剰。2 分割が最適なバランス。

---

## ADR: 呼び出し経路の判断根拠

**判断**: Lambda A は API Gateway、Lambda B は Amplify Functions SDK

**根拠**:
1. **Lambda A（API Gateway）**: Phase 2 で外部連携 API としてそのまま公開可能。Quick MCP / Slack Bot / Teams Bot からも呼べる。API Key で保護
2. **Lambda B（SDK）**: 内部処理のみ。外部に公開する必要がない。API Gateway の設定が不要でシンプル。Amplify SDK 経由で直接呼ぶ

**Phase 2 での認証**:
- Cognito はフロントエンドのログインのみに使用
- API Gateway は API Key で保護（Cognito Authorizer は使わない）
- 外部クライアントには API Key を発行
