# Project Action Router — Unit of Work 依存関係

## 依存マトリクス

| Unit | 依存先 | 依存の種類 |
|---|---|---|
| **Unit 1: Core Engine** | S3（サンプルデータ） | I/O |
| **Unit 2: AI Generation** | Amazon Bedrock | AI サービス |
| **Unit 3: Frontend** | Unit 1（API Gateway） | REST API |
| **Unit 3: Frontend** | Unit 2（Amplify Functions SDK） | SDK 呼び出し |

## Unit 間の依存関係図

```
Unit 3: Frontend
  │
  ├── API Gateway (REST) ──→ Unit 1: Core Engine + Routing
  │                              │
  │                              └──→ S3 (サンプルデータ + 設定)
  │
  └── Amplify SDK ──→ Unit 2: AI Generation
                          │
                          └──→ Amazon Bedrock
```

## 開発順序

```
Phase 1 (P0):
  Unit 1 (Core Engine) ──→ Unit 3 (Frontend: PM Dashboard)
  ※ Unit 1 が動かないと Unit 3 に表示するデータがない

Phase 1 (P1a):
  Unit 1 (Routing 追加) + Unit 2 (AI Generation) ──→ Unit 3 (文面表示追加)
  ※ Unit 1 の Routing と Unit 2 は並行開発可能

Phase 1 (P1b):
  Unit 3 (担当者ビュー追加)

Phase 2:
  Unit 3 (チャット + Cognito)
```

## 並行開発の可能性

| 組み合わせ | 並行可能？ | 理由 |
|---|---|---|
| Unit 1 (P0) + Unit 3 (P0) | △ | Unit 3 は Unit 1 の API レスポンス形式が決まれば、モックで先行開発可能 |
| Unit 1 (P1a Routing) + Unit 2 (P1a AI) | ✅ | 独立した Lambda。並行開発可能 |
| Unit 2 + Unit 3 | △ | Unit 3 は Unit 2 のレスポンス形式が決まれば、モックで先行開発可能 |

## Fallback 依存

Unit 2（AI Generation）が障害の場合：
- Unit 1 は影響なし（ルールベースで完結）
- Unit 3 は「AI 生成文面は未生成」と表示
- キーワードベース判断待ち検出は Unit 1 内で動作（Unit 2 に依存しない）
