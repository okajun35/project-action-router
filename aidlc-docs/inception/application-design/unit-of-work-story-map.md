# Project Action Router — Unit ↔ Story マッピング

## Unit 1: Core Engine + Routing

| Story | タイトル | Phase |
|---|---|---|
| US-01 | サンプルデータの読み込みと正規化 | P0 |
| US-02 | 依存グラフの構築と影響範囲計算 | P0 |
| US-03 | 状態検知指標の計算 | P0 |
| US-04 | 判断待ち検出（キーワードベース） | P0 |
| US-05 | PM Action Priority Score の算出 | P0 |
| US-06 | 詰まりの分類判定 | P0 |
| US-08 | 推奨宛先と Decision Owner の表示 | P1a |
| US-09 | Escalation Package の表示 | P1a |
| US-12 | 時間経過による自動昇格 | P1b |
| US-13 | ロール・関係者指標と Value Impact | P1c |
| US-16 | 外部連携用 REST API | Phase 2 |

**合計**: 11 ストーリー（P0: 6, P1a: 2, P1b: 1, P1c: 1, Phase 2: 1）

---

## Unit 2: AI Generation

| Story | タイトル | Phase |
|---|---|---|
| US-04 | 判断待ち検出（Bedrock 補強） | P1a |
| US-10 | 文面生成 | P1a |

**合計**: 2 ストーリー（P1a: 2）

---

## Unit 3: Frontend

| Story | タイトル | Phase |
|---|---|---|
| US-07 | PM Action Queue の表示 | P0 |
| US-11 | 担当者ビュー | P1b |
| US-14 | Validation Story — メンバータイプ別 | P1c |
| US-15 | コンテキスト付きチャット | Phase 2 |

**合計**: 4 ストーリー（P0: 1, P1b: 1, P1c: 1, Phase 2: 1）

---

## カバレッジ確認

| Story | Unit | 割当済み |
|---|---|---|
| US-01 | Unit 1 | ✅ |
| US-02 | Unit 1 | ✅ |
| US-03 | Unit 1 | ✅ |
| US-04 | Unit 1 (kw) + Unit 2 (LLM) | ✅ |
| US-05 | Unit 1 | ✅ |
| US-06 | Unit 1 | ✅ |
| US-07 | Unit 3 | ✅ |
| US-08 | Unit 1 | ✅ |
| US-09 | Unit 1 | ✅ |
| US-10 | Unit 2 | ✅ |
| US-11 | Unit 3 | ✅ |
| US-12 | Unit 1 | ✅ |
| US-13 | Unit 1 | ✅ |
| US-14 | Unit 3 | ✅ |
| US-15 | Unit 3 | ✅ |
| US-16 | Unit 1 | ✅ |

**全 16 ストーリーが Unit に割当済み。未割当なし。**

---

## Demo Scenario ↔ Unit マッピング

| Demo Scenario | 必要な Unit |
|---|---|
| 🎯 1: レビュー待ちブロック | Unit 1（分類 + Routing）+ Unit 3（表示） |
| 🎯 2: 仕様判断期限超過 | Unit 1（分類 + Escalation Package）+ Unit 2（文面生成）+ Unit 3（表示） |
| 🎯 3: 通知不要 | Unit 1（分類）+ Unit 3（表示しないことの確認） |
