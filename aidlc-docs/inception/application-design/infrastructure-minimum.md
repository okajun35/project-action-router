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
│  │  (認証なし — ハッカソンスコープ)  │   │  (SDK 直接呼び出し)     │          │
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
└─────────────────────────────────────────────────────────────┘

外部連携（Phase 2 以降）:
  Quick MCP / Slack Bot / Teams Bot
    → API Gateway → Lambda A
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
  "Resource": "arn:aws:bedrock:ap-northeast-1:*:model/anthropic.claude-3-haiku-*"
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

- ハッカソンスコープでは認証なし。将来の本番運用時に API Key または Cognito Authorizer を検討する
- レート制限: 100 req/sec（デモ規模では十分）
