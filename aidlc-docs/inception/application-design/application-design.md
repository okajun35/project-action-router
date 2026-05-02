# Project Action Router — Application Design（統合）

本ドキュメントは以下の設計成果物を統合したものです。詳細は各ファイルを参照してください。

## 設計成果物一覧

| ファイル | 内容 |
|---|---|
| [components.md](./components.md) | 13 コンポーネントの定義・責務・Phase |
| [component-methods.md](./component-methods.md) | 各コンポーネントのメソッドシグネチャ |
| [services.md](./services.md) | 3 サービス（Lambda A / Lambda B / Frontend）の定義・ADR |
| [component-dependency.md](./component-dependency.md) | 依存マトリクス・データフロー・ビルド順序 |
| [infrastructure-minimum.md](./infrastructure-minimum.md) | 最小構成図・権限境界（IAM / S3 / API Gateway / Cognito） |

---

## アーキテクチャ概要

### サービス構成

| サービス | デプロイ先 | 呼び出し経路 | 責務 |
|---|---|---|---|
| **Judgment Engine** | Lambda A | API Gateway（REST） | コア判定フロー全体（データ読み込み → 指標計算 → スコアリング → 分類 → ルーティング → Escalation Package） |
| **AI Generation** | Lambda B | Amplify Functions（SDK） | Bedrock 呼び出し（文面生成・判断待ち LLM 検出・チャット応答） |
| **Frontend** | Amplify Hosting | — | PM Dashboard・担当者ビュー・チャット |

### 設計判断（ADR）

1. **Lambda 2 分割**: 判定エンジン（ルールベース）と Bedrock 呼び出しを分離。Bedrock 障害時も Action Queue は表示可能
2. **呼び出し経路の分離**: Lambda A は API Gateway（外部公開可能）、Lambda B は SDK（内部処理のみ）
3. **データ読み込み**: 起動時に S3 から全データをメモリに保持（サンプルデータ規模では問題なし）
4. **認証**: Phase 1 は認証なし、Phase 2 で Cognito（フロントエンドのみ）+ API Key（API Gateway）

### コンポーネント数

| Phase | コンポーネント数 |
|---|---|
| P0 | 8（C1, C2, C3, C4, C5, C9-keyword, C10, C13） |
| P1a | 3（C6, C7, C8） |
| P1b | 2（C5-昇格, C11） |
| P1c | 1（C3-E,F） |
| Phase 2 | 1（C12） |

### ビルド順序（P0）

```
C13 → C1 → C9(kw) → C2 → C3 → C4 → C5 → C10
```

この順序で実装すると、各ステップで動作確認が可能。C10（PM Dashboard）が完成した時点で P0 デモが成立する。

## 開発方針

### テスト戦略

コアロジック（C3: Metric Calculator、C4: Scorer、C5: Action Classifier）は **TDD（テスト駆動開発）** で進める。

- テストを先に書き、期待する分類結果・スコアを fixture で定義する
- Demo Scenario 3 件の期待出力をテストケースとして先に書く
- サンプルデータに対する「正解」を先に決め、ロジックを正解に合わせて実装する

**TDD 対象（ルールベース・入出力が明確）:**
- C3: Metric Calculator — fixture ベースの単体テスト
- C4: Scorer — 重み × 指標値の計算結果テスト
- C5: Action Classifier — 境界値テスト（分類の閾値付近）
- C6: Action Router — 体制図・ロール別の組み合わせテスト
- C7: Escalation Package Builder — 必須項目の存在チェック

**TDD 対象外（外部依存・UI）:**
- C8: Message Generator — Bedrock 依存。禁止表現チェック + snapshot test
- C9: Decision Wait Detector（LLM）— Bedrock 依存。キーワード版のみ TDD
- C10-C12: フロントエンド — Playwright による主要シナリオ確認
- C1: Sample Adapter — 統合テスト（実データ読み込み確認）
