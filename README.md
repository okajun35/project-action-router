# Project Action Router — 催促ゼロ、判断待ちゼロ

> PM / PdM が探さなくても、聞かなくても、催促しなくても、
> プロジェクトの詰まり・判断待ち・後続影響を検出し、
> 誰に何を相談し、誰に何を決めてもらうべきかまで出す。

## AWS Summit Japan 2026 AI-DLC ハッカソン

テーマ：「人をダメにするサービス」

---

## Inception フェーズ成果物

AI-DLC（AI-Driven Development Lifecycle）の Inception フェーズで作成した成果物です。

### 1. 要件分析
- [要件定義書](aidlc-docs/inception/requirements/requirements.md)

### 2. ユーザーストーリー
- [ペルソナ定義](aidlc-docs/inception/user-stories/personas.md)（7 ペルソナ）
- [ユーザーストーリー](aidlc-docs/inception/user-stories/stories.md)（16 ストーリー）

### 3. アプリケーション設計
- [統合設計ドキュメント](aidlc-docs/inception/application-design/application-design.md)
- [コンポーネント定義](aidlc-docs/inception/application-design/components.md)（13 コンポーネント）
- [コンポーネントメソッド](aidlc-docs/inception/application-design/component-methods.md)
- [サービス層定義](aidlc-docs/inception/application-design/services.md)（Lambda A / Lambda B / Frontend + ADR）
- [コンポーネント依存関係](aidlc-docs/inception/application-design/component-dependency.md)
- [最小構成図と権限境界](aidlc-docs/inception/application-design/infrastructure-minimum.md)

### 4. Unit of Work 計画
- [Unit 定義](aidlc-docs/inception/application-design/unit-of-work.md)（3 Unit）
- [Unit 依存関係](aidlc-docs/inception/application-design/unit-of-work-dependency.md)
- [Unit ↔ Story マッピング](aidlc-docs/inception/application-design/unit-of-work-story-map.md)

### ワークフロー管理
- [AI-DLC 状態管理](aidlc-docs/aidlc-state.md)
- [実行計画](aidlc-docs/inception/plans/execution-plan.md)
- [監査ログ](aidlc-docs/audit.md)

---

## プロダクト概要

### 何をするか

チケット情報（Redmine / Jira 風）、会話ログ（Teams / Slack 風）、体制図、マイルストーンを入力として：

1. **詰まりを検出** — 遅延・判断待ち・後続影響・リスクを 4 分類（Issue / Risk / Decision / Dependency）で識別
2. **優先度を付ける** — PM Action Priority Score（ルールベース＋数値計算）で今日介入すべき順に並べる
3. **誰を動かすか決める** — 解消キーパーソン、Decision Owner、Decision Deadline を特定
4. **文面まで出す** — Anti-Blame Design に準拠した送信用文面を生成

### Amazon Quick との関係

Project Action Router は **単独で完結するプロダクト** です。Amazon Quick やその他の特定サービスに依存しません。Quick は将来の連携先の一つであり、唯一の連携先ではありません。詳細は[要件定義書 セクション 2](aidlc-docs/inception/requirements/requirements.md)を参照。

### 技術スタック

- **フロントエンド**: React（Vite SPA）on Amplify Hosting
- **バックエンド**: AWS Lambda × 2（判定エンジン + AI 生成）
- **データ**: S3（サンプルデータ + 設定）
- **AI**: Amazon Bedrock（文面生成、判断待ち検出）
- **インフラ**: AWS Amplify

### 開発フェーズ

| Phase | 日程 | 目標 |
|---|---|---|
| Phase 1（予選 MVP） | 〜5/30 | コア判定ロジック + PM Dashboard |
| Phase 2（決勝） | 〜6/26 | チャット + 外部連携 API + Cognito + AWS デプロイ |
| Phase 3（将来） | ハッカソン後 | 実プロジェクト管理ツール連携（Read-only 優先） |

## 開発環境

Docker で環境を統一しています。詳細は [docs/SETUP.md](docs/SETUP.md) を参照。

```bash
git clone https://github.com/okajun35/project-action-router.git
cd project-action-router
docker compose up -d
docker compose exec dev bash
```
