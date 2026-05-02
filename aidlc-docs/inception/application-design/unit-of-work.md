# Project Action Router — Unit of Work 定義

## Unit 構成（3 Unit）

---

### Unit 1: Core Engine + Routing（Lambda A）

| 項目 | 内容 |
|---|---|
| **デプロイ先** | Lambda A（API Gateway 経由） |
| **コンポーネント** | C1, C2, C3, C4, C5, C6, C7, C9（keyword）, C13 |
| **Phase** | P0（C1-C5, C9-kw, C13）/ P1a（C6, C7）/ P1b（C5-昇格）/ P1c（C3-E,F） |
| **責務** | プロダクトの全コアロジック。データ読み込み → Context Packet → 指標計算 → スコアリング → 分類判定 → 推奨宛先 → Escalation Package |
| **テスト** | TDD（fixture ベース、境界値、組み合わせ） |
| **重要度** | **最重要。ここが動かないと全体が動かない。チューニングもここで行う** |

#### 内部モジュール構成

```
/amplify/functions/judgment-engine/
  /src/
    /adapters/          ← C1: Sample Adapter Layer
      issue-adapter.ts
      conversation-adapter.ts
      org-adapter.ts
      milestone-adapter.ts
    /context/           ← C2: Context Packet Builder
      context-builder.ts
      dependency-graph.ts
    /metrics/           ← C3: Metric Calculator
      state-metrics.ts       (A)
      impact-metrics.ts      (B)
      decision-metrics.ts    (C)
      risk-metrics.ts        (D)
      role-metrics.ts        (E, P1c)
      value-metrics.ts       (F, P1c)
    /scoring/           ← C4: Scorer
      scorer.ts
      sub-scores.ts
      confidence.ts
    /classifier/        ← C5: Action Classifier
      classifier.ts
      escalation-rules.ts
      time-escalation.ts    (P1b)
    /routing/           ← C6: Action Router (P1a)
      action-router.ts
      decision-owner.ts
      decision-deadline.ts
      resolution-power.ts
    /escalation/        ← C7: Escalation Package Builder (P1a)
      package-builder.ts
      neglect-scenario.ts
    /detection/         ← C9: Decision Wait Detector (keyword)
      keyword-detector.ts
    /config/            ← C13: Config Loader
      config-loader.ts
      default-config.ts
    /types/             ← 共通型定義
      context-packet.ts
      metrics.ts
      actions.ts
      config.ts
    handler.ts          ← Lambda エントリポイント
  /test/
    /fixtures/          ← サンプルデータ fixture
    /metrics/           ← Metric Calculator テスト
    /scoring/           ← Scorer テスト
    /classifier/        ← Classifier テスト
    /routing/           ← Router テスト
```

---

### Unit 2: AI Generation（Lambda B）

| 項目 | 内容 |
|---|---|
| **デプロイ先** | Lambda B（Amplify Functions SDK 経由） |
| **コンポーネント** | C8, C9（LLM） |
| **Phase** | P1a |
| **責務** | Bedrock 文面生成、LLM 判断待ち検出、Fallback テンプレート |
| **テスト** | snapshot test + 禁止表現チェック |

#### 内部モジュール構成

```
/amplify/functions/ai-generation/
  /src/
    /message/           ← C8: Message Generator
      generator.ts
      templates.ts          (Fallback テンプレート)
      anti-blame.ts         (禁止表現チェック)
    /detection/         ← C9: Decision Wait Detector (LLM)
      llm-detector.ts
    /bedrock/           ← Bedrock クライアント
      client.ts
      prompts.ts
    /types/
      messages.ts
    handler.ts          ← Lambda エントリポイント
  /test/
    /message/
    /detection/
```

---

### Unit 3: Frontend（React Vite SPA）

| 項目 | 内容 |
|---|---|
| **デプロイ先** | Amplify Hosting |
| **コンポーネント** | C10, C11, C12 |
| **Phase** | P0（C10）/ P1b（C11）/ Phase 2（C12, Cognito） |
| **責務** | PM Dashboard、担当者ビュー、チャット、認証（Phase 2） |
| **テスト** | Playwright |

#### 内部モジュール構成

```
/src/
  /components/
    /action-queue/      ← C10: PM Dashboard
      ActionQueue.tsx
      ActionDetail.tsx
      EscalationView.tsx
      MessagePreview.tsx
      FilterBar.tsx
    /member-view/       ← C11: Member View (P1b)
      MemberSelector.tsx
      MemberActions.tsx
    /chat/              ← C12: Chat Interface (Phase 2)
      ChatPanel.tsx
    /common/
      ConfidenceBadge.tsx
      EvidenceTags.tsx
      Layout.tsx
  /hooks/
    useActionQueue.ts
    useMessageGeneration.ts
  /api/
    judgment-engine.ts    (API Gateway 呼び出し)
    ai-generation.ts      (Amplify Functions SDK 呼び出し)
  /types/
    actions.ts
    config.ts
  App.tsx
  main.tsx
/e2e/
  action-queue.spec.ts
  member-view.spec.ts
```

---

## コード構成（Amplify 標準）

```
project-action-router/
├── amplify/
│   ├── functions/
│   │   ├── judgment-engine/     ← Unit 1: Core Engine + Routing
│   │   │   ├── src/
│   │   │   ├── test/
│   │   │   └── package.json
│   │   └── ai-generation/       ← Unit 2: AI Generation
│   │       ├── src/
│   │       ├── test/
│   │       └── package.json
│   ├── data/                    ← サンプルデータ（S3 にデプロイ）
│   │   ├── issues.json
│   │   ├── conversations.json
│   │   ├── org.yaml
│   │   ├── milestones.json
│   │   └── config.json
│   └── backend.ts               ← Amplify バックエンド定義
├── shared/                       ← Unit 1 / Unit 2 共有型定義
│   └── types/
│       ├── context-packet.ts
│       ├── metrics.ts
│       ├── actions.ts
│       ├── escalation-package.ts
│       ├── messages.ts
│       └── config.ts
├── src/                          ← Unit 3: Frontend
│   ├── components/
│   ├── hooks/
│   ├── api/
│   ├── types/
│   ├── App.tsx
│   └── main.tsx
├── e2e/                          ← E2E テスト
├── aidlc-docs/                   ← AI-DLC ドキュメント
├── package.json
├── vite.config.ts
└── tsconfig.json
```

## 設計上の注記

### 共有型の管理
Unit 1（Lambda A）と Unit 2（Lambda B）は別 Lambda だが、`/shared/types/` で型定義を共有する。型のズレを防ぐため、共通型は必ずここに置き、各 Lambda から参照する。

### Unit 3 → Unit 2 の直接呼び出し（MVP 限定）
MVP では Frontend（Unit 3）から Unit 2（AI Generation）を Amplify Functions SDK で直接呼び出す。これにより UI 側に一部オーケストレーション責務が寄るが、Bedrock 障害時の Fallback 表示が容易になるメリットがある。Phase 2 以降は Backend API 側で Unit 1 / Unit 2 の呼び出しを集約することを検討する。

### Demo Scenario の実装順序
- **P0 で成立**: Scenario 1（分類 + Queue 表示の一部）、Scenario 3（通知不要）
- **P1a で成立**: Scenario 2（Escalation Package + 文面生成）
- **P1b で追加**: 担当者ビュー

P0 → P1a → P1b の順で実装し、各段階で対応する Demo Scenario が動作することを確認する。
