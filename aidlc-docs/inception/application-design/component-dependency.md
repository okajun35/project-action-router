# Project Action Router — コンポーネント依存関係

## 依存マトリクス

| コンポーネント | 依存先 | 依存の種類 |
|---|---|---|
| C1: Sample Adapter | S3 | I/O（データ読み込み） |
| C2: Context Packet Builder | C1（Issue[], Role[], Milestone[]）, C9（DecisionSignal[]） | データ入力 |
| C3: Metric Calculator | C2 | データ入力 |
| C4: Scorer | C3, C13 | データ入力 + 設定 |
| C5: Action Classifier | C4, C13 | データ入力 + 設定 |
| C6: Action Router | C5, C2（roles, graph） | データ入力 |
| C7: Escalation Pkg Builder | C6, C2 | データ入力 |
| C8: Message Generator | C6 or C7, Bedrock | データ入力 + AI |
| C9: Decision Wait Detector | C1（Conversation[]）, Bedrock（P1a） | データ入力 + AI |
| C10: PM Dashboard | Lambda A（API Gateway） | API 呼び出し |
| C11: Member View | Lambda A（API Gateway） | API 呼び出し |
| C12: Chat Interface | Lambda B（SDK） | SDK 呼び出し |
| C13: Config Loader | S3 | I/O（設定読み込み） |

## データフロー（P0 コアフロー）

```
S3 (サンプルデータ)
  │
  v
C1: Sample Adapter Layer
  │ Issue[], Conversation[], Role[], Milestone[]
  v
C9: Decision Wait Detector (keyword) ──┐
  │ DecisionSignal[]                    │
  v                                     │
C2: Context Packet Builder <────────────┘
  │ ContextPacket (issues, conversations, roles, milestones, dependency_graph)
  v
C3: Metric Calculator
  │ MetricResult[]
  v
C4: Scorer
  │ ScoredItem[] (priority_score, confidence, sub_scores)
  v
C5: Action Classifier
  │ ClassifiedAction[] (主分類, 副分類, evidence, reason_tags)
  v
C10: PM Dashboard ← API Gateway ← Lambda A
```

## データフロー（P1a 追加分）

```
ClassifiedAction[]
  │
  v
C6: Action Router
  │ RoutedAction[] (recipients, decision_owner, deadline, block_resolution_power)
  ├──────────────────────┐
  v                      v
C7: Escalation Pkg    C8: Message Generator ← Lambda B (Bedrock)
  │                      │
  v                      v
EscalationPackage     GeneratedMessage
  │                      │
  └──────────┬───────────┘
             v
C10: PM Dashboard (詳細表示 + 文面コピー)
```

## ビルド順序（推奨）

P0 の実装順序は依存関係に従う：

```
1. C13: Config Loader（設定の基盤）
2. C1: Sample Adapter Layer（データ入力の基盤）
3. C9: Decision Wait Detector（キーワードベース）
4. C2: Context Packet Builder（統合）
5. C3: Metric Calculator（指標計算）
6. C4: Scorer（スコアリング）
7. C5: Action Classifier（分類判定）
8. C10: PM Dashboard（表示）← ここで P0 デモ可能
```

P1a の追加：
```
9. C6: Action Router
10. C7: Escalation Package Builder
11. C8: Message Generator（Lambda B + Bedrock）
12. C10: PM Dashboard（詳細表示追加）
```
