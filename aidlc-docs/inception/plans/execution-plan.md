# Execution Plan — Project Action Router

## Detailed Analysis Summary

### Project Type
- **Greenfield**（新規プロジェクト）

### Change Impact Assessment
- **User-facing changes**: Yes — PM Dashboard、担当者ビュー、コンテキスト付きチャット
- **Structural changes**: Yes — 新規アーキテクチャ（React + Lambda + S3 + Bedrock）
- **Data model changes**: Yes — Context Packet、4 分類モデル、Escalation Package
- **API changes**: Yes — REST API（Phase 2）
- **NFR impact**: Yes — Bedrock 依存、Fallback Policy、セキュリティ最低限

### Risk Assessment
- **Risk Level**: Medium
- **Rollback Complexity**: Easy（Greenfield、デプロイ前は影響なし）
- **Testing Complexity**: Moderate（スコアリングロジック + Bedrock 連携 + フロントエンド）

---

## Workflow Visualization

```mermaid
flowchart TD
    Start(["User Request"])
    
    subgraph INCEPTION["🔵 INCEPTION PHASE"]
        WD["Workspace Detection<br/><b>COMPLETED</b>"]
        RA["Requirements Analysis<br/><b>COMPLETED</b>"]
        US["User Stories<br/><b>COMPLETED</b>"]
        WP["Workflow Planning<br/><b>COMPLETED</b>"]
        AD["Application Design<br/><b>EXECUTE</b>"]
        UG["Units Generation<br/><b>EXECUTE</b>"]
    end
    
    subgraph CONSTRUCTION["🟢 CONSTRUCTION PHASE"]
        FD["Functional Design<br/><b>EXECUTE</b>"]
        NFRA["NFR Requirements<br/><b>SKIP</b>"]
        NFRD["NFR Design<br/><b>SKIP</b>"]
        ID["Infrastructure Design<br/><b>SKIP</b>"]
        CG["Code Generation<br/>(Planning + Generation)<br/><b>EXECUTE</b>"]
        BT["Build and Test<br/><b>EXECUTE</b>"]
    end
    
    Start --> WD
    WD --> RA
    RA --> US
    US --> WP
    WP --> AD
    AD --> UG
    UG --> FD
    FD --> CG
    CG --> BT
    BT --> End(["Complete"])

    style WD fill:#4CAF50,stroke:#1B5E20,stroke-width:3px,color:#fff
    style RA fill:#4CAF50,stroke:#1B5E20,stroke-width:3px,color:#fff
    style US fill:#4CAF50,stroke:#1B5E20,stroke-width:3px,color:#fff
    style WP fill:#4CAF50,stroke:#1B5E20,stroke-width:3px,color:#fff
    style AD fill:#FFA726,stroke:#E65100,stroke-width:3px,stroke-dasharray: 5 5,color:#000
    style UG fill:#FFA726,stroke:#E65100,stroke-width:3px,stroke-dasharray: 5 5,color:#000
    style FD fill:#FFA726,stroke:#E65100,stroke-width:3px,stroke-dasharray: 5 5,color:#000
    style NFRA fill:#BDBDBD,stroke:#424242,stroke-width:2px,stroke-dasharray: 5 5,color:#000
    style NFRD fill:#BDBDBD,stroke:#424242,stroke-width:2px,stroke-dasharray: 5 5,color:#000
    style ID fill:#BDBDBD,stroke:#424242,stroke-width:2px,stroke-dasharray: 5 5,color:#000
    style CG fill:#4CAF50,stroke:#1B5E20,stroke-width:3px,color:#fff
    style BT fill:#4CAF50,stroke:#1B5E20,stroke-width:3px,color:#fff
    style INCEPTION fill:#BBDEFB,stroke:#1565C0,stroke-width:3px,color:#000
    style CONSTRUCTION fill:#C8E6C9,stroke:#2E7D32,stroke-width:3px,color:#000
    style Start fill:#CE93D8,stroke:#6A1B9A,stroke-width:3px,color:#000
    style End fill:#CE93D8,stroke:#6A1B9A,stroke-width:3px,color:#000
    linkStyle default stroke:#333,stroke-width:2px
```

### Text Alternative
```
INCEPTION PHASE:
  ✅ Workspace Detection (COMPLETED)
  ✅ Requirements Analysis (COMPLETED)
  ✅ User Stories (COMPLETED)
  ✅ Workflow Planning (COMPLETED)
  🔶 Application Design (EXECUTE)
  🔶 Units Generation (EXECUTE)

CONSTRUCTION PHASE:
  🔶 Functional Design (EXECUTE, per-unit)
  ⬜ NFR Requirements (SKIP)
  ⬜ NFR Design (SKIP)
  ⬜ Infrastructure Design (SKIP)
  ✅ Code Generation (EXECUTE, per-unit)
  ✅ Build and Test (EXECUTE)
```

---

## Phases to Execute

### 🔵 INCEPTION PHASE
- [x] Workspace Detection (COMPLETED)
- [x] Requirements Analysis (COMPLETED)
- [x] User Stories (COMPLETED)
- [x] Workflow Planning (COMPLETED)
- [ ] **Application Design — EXECUTE**
  - **Rationale**: 新規プロジェクトで複数コンポーネント（Data Loader, Context Packet Builder, Metric Calculator, Action Classifier, Action Router, Message Generator, PM Dashboard, 担当者ビュー）が必要。コンポーネント間の依存関係とサービス層の設計が必要。Adapter Strategy の具体化も必要。最小構成図と権限境界（IAM / S3 / Bedrock / CloudWatch / API 経路）も本ステージに含める。
- [ ] **Units Generation — EXECUTE**
  - **Rationale**: 複数の独立した Unit に分解可能（コアエンジン / フロントエンド / Bedrock 連携 / サンプルデータ）。Phase 1 の P0/P1a/P1b/P1c に対応した Unit 分解が書類審査の「Unit 分解の適切さ」に直結。

### 🟢 CONSTRUCTION PHASE
- [ ] **Functional Design — EXECUTE（per-unit）**
  - **Rationale**: スコアリングロジック、分類ルール、Escalation Package の詳細設計が必要。Scoring Policy v0.1 の具体的な実装仕様を定義する。
- [ ] **NFR Requirements — SKIP**
  - **Rationale**: 要件定義書の NFR-01〜NFR-07 で技術スタック・セキュリティ・ログ・コストが十分に定義済み。追加の NFR 分析は不要。
- [ ] **NFR Design — SKIP**
  - **Rationale**: NFR Requirements をスキップするため、NFR Design も不要。Fallback Policy は要件定義書に記載済み。
- [ ] **Infrastructure Design — SKIP（最小構成図と権限境界は Application Design に含める）**
  - **Rationale**: 詳細なインフラ設計書は不要だが、最小構成図（React/Vite SPA → Lambda → S3/Bedrock）と権限境界（IAM ロール、S3 アクセス制御、Bedrock InvokeModel 権限）は Application Design のセクションとして記載する。将来の API 公開（REST API / Lambda invoke）の経路も概要レベルで示す。
- [ ] **Code Generation — EXECUTE（per-unit、ALWAYS）**
  - **Rationale**: 実装の計画と生成。
- [ ] **Build and Test — EXECUTE（ALWAYS）**
  - **Rationale**: ビルド・テスト・検証。

---

## Estimated Timeline

| Phase | Stage | 見積もり |
|---|---|---|
| INCEPTION | Application Design | 1 セッション |
| INCEPTION | Units Generation | 1 セッション |
| CONSTRUCTION | Functional Design（per-unit） | Unit 数 × 1 セッション |
| CONSTRUCTION | Code Generation（per-unit） | Unit 数 × 2-3 セッション |
| CONSTRUCTION | Build and Test | 1 セッション |

---

## Success Criteria
- **Primary Goal**: 5/30 予選で Demo Scenario 3 件が動作するMVP
- **Key Deliverables**: 
  - P0 機能（7 ストーリー）が動作する
  - PM Action Queue が表示される
  - 分類判定が正しく動作する
- **Quality Gates**:
  - Acceptance Criteria（セクション 16）の機能・非機能基準を満たす
  - Demo Scenario 3 件が正常に動作する
  - Bedrock 障害時に Fallback が動作する
