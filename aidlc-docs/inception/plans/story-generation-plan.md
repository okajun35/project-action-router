# Project Action Router — Story Generation Plan

## 概要

要件定義書（requirements.md）をもとに、Project Action Router のユーザーストーリーとペルソナを生成する。

---

## Part 1: 計画の質問

以下の質問に回答してください。各質問の `[Answer]:` タグの後に選択肢の文字を記入してください。

---

### ペルソナ設計

## Question 1
Project Action Router の主要ペルソナとして以下を想定しています。過不足はありますか？

- **PM 山崎**:プロジェクトマネージャー。毎朝 Action Queue を確認し、今日の介入先を決める
- **担当者 佐藤**: 開発メンバー。自分のチケットの分類結果と推奨相談先を確認する
- **PO 鈴木**: プロダクトオーナー。仕様判断・優先順位判断の Decision Owner として呼ばれる
- **Tech Lead 田中**: 技術判断の Decision Owner。レビュー承認者。解消キーパーソンになりやすい

A) この 4 ペルソナで十分
B) PdM を独立ペルソナとして追加したい（PM とは別の視点）
C) スポンサー / 顧客窓口も追加したい
D) Other (please describe after [Answer]: tag below)

[Answer]: D: 一般メンバーを追加

---

### ストーリー分解アプローチ

## Question 2
ストーリーの分解方法はどれが適切ですか？

A) **ペルソナベース**: PM のストーリー群、担当者のストーリー群、PO のストーリー群に分ける
B) **ユーザージャーニーベース**: 「朝の Action Queue 確認」「詰まり検出→相談」「エスカレーション対応」のフロー単位
C) **機能ベース**: FR-01〜FR-13 に対応するストーリー群
D) **ハイブリッド**: ペルソナ × ジャーニーの組み合わせ（ペルソナごとに主要ジャーニーを定義）
E) Other (please describe after [Answer]: tag below)

[Answer]: Cで進むが、C（機能ベース）。 ただし、各ストーリーに「誰が使うか」（ペルソナタグ）を記載

---

### ストーリーの粒度

## Question 3
ストーリーの粒度はどのレベルが適切ですか？

A) **Epic レベル**: 大きな機能単位（例：「PM として Action Queue を確認できる」）。5〜8 ストーリー程度
B) **Feature レベル**: 中程度の粒度（例：「PM として、エスカレーション候補の Escalation Package を確認できる」）。10〜15 ストーリー程度
C) **Task レベル**: 細かい粒度（例：「PM として、Action Queue の各項目の Confidence を★表示で確認できる」）。20+ ストーリー
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---

### 受入基準の詳細度

## Question 4
各ストーリーの受入基準（Acceptance Criteria）はどの程度詳しく書きますか？

A) **Given-When-Then 形式**: 各ストーリーに 2〜4 個の Given-When-Then シナリオ
B) **チェックリスト形式**: 各ストーリーに 3〜5 個の確認項目
C) **最小限**: 各ストーリーに 1〜2 行の受入条件のみ（詳細は Functional Design で）
D) Other (please describe after [Answer]: tag below)

[Answer]: B

---

### Phase 対応

## Question 5
ストーリーに Phase 1（P0/P1/P2）/ Phase 2 のタグを付けますか？

A) はい — 各ストーリーに Phase と優先度タグを付ける
B) いいえ — ストーリーは Phase に依存しない。Phase 対応は Workflow Planning で扱う
C) Other (please describe after [Answer]: tag below)

[Answer]: A

---

### Demo Scenario との対応

## Question 6
Demo Scenario 3 件（レビュー待ちブロック / 仕様判断期限超過 / 通知不要）に対応するストーリーを明示的に作りますか？

A) はい — Demo Scenario ごとにストーリーを作り、受入基準にデモでの確認ポイントを含める
B) いいえ — Demo Scenario は別管理。ストーリーは機能単位で作る
C) ハイブリッド — 通常のストーリーに Demo Scenario タグを付けて対応関係を示す
D) Other (please describe after [Answer]: tag below)

[Answer]: C

---

## Part 2: 生成ステップ（承認後に実行）

- [x] Step 1: ペルソナ定義（personas.md）
- [x] Step 2: ユーザーストーリー生成（stories.md）
- [x] Step 3: ストーリーと要件（FR）の対応マッピング
- [x] Step 4: ストーリーと Demo Scenario の対応マッピング
- [x] Step 5: INVEST 基準の検証
- [x] Step 6: レビュー・承認

---
