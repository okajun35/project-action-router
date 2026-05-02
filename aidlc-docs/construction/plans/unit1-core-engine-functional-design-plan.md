# Unit 1: Core Engine + Routing — Functional Design Plan

## 対象

Unit 1 P0 のコアロジック（C1〜C5, C9-keyword, C13）の詳細ビジネスロジック設計。

## 生成ステップ

- [x] Step 1: ドメインエンティティ定義（domain-entities.md）
- [x] Step 2: ビジネスロジックモデル（business-logic-model.md）
- [x] Step 3: ビジネスルール（business-rules.md）
- [x] Step 4: レビュー・承認

---

## 質問

要件定義書で多くの設計判断が済んでいるため、質問は実装判断に直結するものに絞ります。

## Question 1
サンプルデータの「現在日時」はどう扱いますか？delay_days や decision_age_days の計算に必要です。

A) システム時刻（new Date()）を使う。サンプルデータの日付は過去の固定日付にする
B) サンプルデータに「基準日」フィールドを持たせ、その日付を「今日」として計算する（デモで日付を自由に設定可能）
C) Other (please describe after [Answer]: tag below)

[Answer]: B

---

## Question 2
依存グラフで循環依存が検出された場合、どう扱いますか？

A) 循環に含まれるチケットの downstream_count / total_float を「計算不能」とし、Confidence を下げる
B) 循環を検出したら警告ログを出し、循環部分を無視して計算を続行する
C) Other (please describe after [Answer]: tag below)

[Answer]: A

---

## Question 3
Metric Calculator の各指標の値域と正規化について。min-max 正規化の「max」はどう決めますか？

A) サンプルデータ内の最大値を max とする（データ依存）
B) 固定の上限値を設定 JSON で定義する（例：delay_days の max = 30 日）
C) Other (please describe after [Answer]: tag below)

[Answer]: B

---
