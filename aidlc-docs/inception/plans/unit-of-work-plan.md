# Project Action Router — Unit of Work Plan

## 概要

Application Design で定義した 13 コンポーネント・3 サービスを、開発可能な Unit of Work に分解する。

---

## 生成ステップ

- [x] Step 1: Unit 定義（unit-of-work.md）
- [x] Step 2: Unit 依存関係（unit-of-work-dependency.md）
- [x] Step 3: Unit ↔ Story マッピング（unit-of-work-story-map.md）
- [x] Step 4: コード構成（ディレクトリ構造）
- [x] Step 5: レビュー・承認

---

## Unit 分解案

Application Design のビルド順序と Phase 優先度を踏まえ、以下の 4 Unit を提案します。

### Unit 1: Core Engine（Lambda A のコアロジック）
- **コンポーネント**: C1, C2, C3, C4, C5, C9（keyword）, C13
- **Phase**: P0
- **責務**: データ読み込み → Context Packet → 指標計算 → スコアリング → 分類判定
- **テスト**: TDD（fixture ベース）

### Unit 2: Action Routing & Escalation（Lambda A の拡張）
- **コンポーネント**: C6, C7
- **Phase**: P1a
- **責務**: 推奨宛先決定、Decision Owner/Deadline、Escalation Package 構築
- **テスト**: TDD（組み合わせテスト）

### Unit 3: AI Generation（Lambda B）
- **コンポーネント**: C8, C9（LLM）
- **Phase**: P1a
- **責務**: Bedrock 文面生成、LLM 判断待ち検出、Fallback
- **テスト**: snapshot test + 禁止表現チェック

### Unit 4: Frontend（React Vite SPA）
- **コンポーネント**: C10, C11, C12
- **Phase**: P0（C10）/ P1b（C11）/ Phase 2（C12）
- **責務**: PM Dashboard、担当者ビュー、チャット
- **テスト**: Playwright

---

## 質問

## Question 1
上記の 4 Unit 分解で進めますか？

A) この 4 Unit で進める
B) Unit 1 をさらに分割したい（例：Data Layer と Logic Layer に分ける）
C) Unit 2 を Unit 1 に統合したい（Lambda A は 1 Unit にする）
D) Other (please describe after [Answer]: tag below)

[Answer]: C

---

## Question 2
ディレクトリ構成はどうしますか？

A) **モノレポ（フラット）**: 1 リポジトリに全 Unit を配置。`/packages/core-engine/`, `/packages/ai-generation/`, `/packages/frontend/` のような構成
B) **モノレポ（Amplify 標準）**: Amplify のディレクトリ規約に従う。`/amplify/functions/`, `/src/`（フロントエンド）
C) **機能別フラット**: `/src/adapters/`, `/src/engine/`, `/src/api/`, `/src/frontend/` のようにソースコード内で分ける
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---
