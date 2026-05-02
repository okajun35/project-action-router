# Project Action Router — 最小構成図と権限境界

## 最小構成図

```
┌─────────────────────────────────────────────────────────────┐
│                        AWS Cloud                            │
│                                                             │
│  ┌───────────────────────────────────────────────────────┐  │
│  │  Amplify Hosting (HTTPS)                              │  │
│  │  React Vite SPA                                       │  │
│  │  C10: PM Dashboard / C11: Member View / C12: Chat     │  │
│  └──────────┬──────────────────────┬─────────────────────┘  │
│             │                      │                         │
│             │ REST (HTTPS)         │ Amplify SDK             │
│             v                      v                         │
│  ┌─────────────────┐   ┌─────────────────────────┐          │
│  │  API Gateway     │   │  Amplify Functions      │          │
│  │  (API Key 認証)  │   │  (SDK 直接呼び出し)     │          │
│  └────────┬────────┘   └──────────┬──────────────┘          │
│           v                       v                          │
│  ┌─────────────────┐   ┌─────────────────────────┐          │
│  │  Lambda A        │   │  Lambda B                │          │
│  │  Judgment Engine │   │  AI Generation           │          │
│  │  (256MB, 30s)    │   │  (512MB, 60s)            │          │
│  └──┬─────┬────────┘   └──────────┬──────────────┘          │
│     │     │                        │                         │
│     v     v                        v                         │
│  ┌─────┐ ┌──────────┐   ┌─────────────────┐                │
│  │ S3  │ │CloudWatch│   │ Amazon Bedrock   │                │
│  │     │ │  Logs    │   │ (Claude Haiku)   │                │
│  └─────┘ └──────────┘   └─────────────────┘                │
│                                                             │
│  Phase 2 追加:                                              │
│  ┌─────────────────┐                                        │
│  │ Amazon Cognito   │                                       │
│  │ (User Pool)      │                                       │
│  └─────────────────┘                                        │
│                                                             │
└─────────────────────────────────────────────────────────────┘

外部連携（Phase 2 以降）:
  Quick MCP / Slack Bot / Teams Bot
    → API Gateway (API Key) → Lambda A
```

## 権限境界（IAM ロール）

### Lambda A: Judgment Engine

```json
{
  "Effect": "Allow",
  "Action": [
    "s3:GetObject"
  ],
  "Resource": "arn:aws:s3:::project-action-router-data/*"
}
```
```json
{
  "Effect": "Allow",
  "Action": [
    "logs:CreateLogGroup",
    "logs:CreateLogStream",
    "logs:PutLogEvents"
  ],
  "Resource": "arn:aws:logs:*:*:log-group:/aws/lambda/par-judgment-engine:*"
}
```

### Lambda B: AI Generation

```json
{
  "Effect": "Allow",
  "Action": [
    "bedrock:InvokeModel"
  ],
  "Resource": "arn:aws:bedrock:*:*:model/anthropic.claude-3-haiku-*"
}
```
```json
{
  "Effect": "Allow",
  "Action": [
    "logs:CreateLogGroup",
    "logs:CreateLogStream",
    "logs:PutLogEvents"
  ],
  "Resource": "arn:aws:logs:*:*:log-group:/aws/lambda/par-ai-generation:*"
}
```

### S3 バケットポリシー

```json
{
  "Effect": "Deny",
  "Principal": "*",
  "Action": "s3:*",
  "Resource": "arn:aws:s3:::project-action-router-data/*",
  "Condition": {
    "Bool": { "aws:SecureTransport": "false" }
  }
}
```

- パブリックアクセスブロック: 全有効
- Lambda A の IAM ロールからのみ GetObject を許可
- HTTPS のみ（HTTP 拒否）

### API Gateway

- **Phase 1**: API Key 認証（Usage Plan + API Key）
- **Phase 2**: API Key 認証を維持。Cognito はフロントエンドのログインのみ
- レート制限: 100 req/sec（デモ規模では十分）

### Phase 2: Cognito

- Cognito User Pool にデモ用ユーザーを事前登録（PM 山崎、担当者 佐藤、PO/PdM 鈴木、Tech Lead 田中）
- フロントエンドで Amplify Auth を使用してログイン
- ログインユーザーの属性（role）に応じて PM ビュー / 担当者ビューを自動切り替え
- API Gateway の認証には使わない（API Key で保護）
