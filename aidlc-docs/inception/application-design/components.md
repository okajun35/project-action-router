# Project Action Router — コンポーネント定義

## C1: Sample Adapter Layer

| 項目 | 内容 |
|---|---|
| **責務** | 外部データソースからの読み込みと正規化。コアロジックをデータソースに依存させない |
| **構成** | sample-issue-json-adapter, sample-conversation-json-adapter, sample-org-yaml-adapter, sample-milestone-json-adapter |
| **入力** | S3 上のサンプルデータ（JSON / YAML） |
| **出力** | 正規化された各データ型（Issue[], Conversation[], Role[], Milestone[]） |
| **Phase** | P0 |

## C2: Context Packet Builder

| 項目 | 内容 |
|---|---|
| **責務** | 複数データソースを 1 つの Context Packet に統合。チケット・会話・ロール・マイルストーンの関連付け。依存グラフの構築。詰まりの 4 分類（Issue/Risk/Decision/Dependency）への初期分類 |
| **入力** | C1 の出力（Issue[], Conversation[], Role[], Milestone[]） |
| **出力** | ContextPacket（issues, conversations, roles, milestones, dependency_graph） |
| **Phase** | P0 |

## C3: Metric Calculator

| 項目 | 内容 |
|---|---|
| **責務** | 6 カテゴリ（A〜F）の指標を計算。依存グラフから影響範囲を算出 |
| **入力** | ContextPacket |
| **出力** | MetricResult[]（各チケットの全指標値） |
| **Phase** | P0（A〜D）/ P1c（E, F） |

## C4: Scorer

| 項目 | 内容 |
|---|---|
| **責務** | PM Action Priority Score の算出。Scoring Policy v0.1 に従い 4 サブスコアを計算。Confidence Score を別軸で算出 |
| **入力** | MetricResult[] + 設定 JSON（重み） |
| **出力** | ScoredItem[]（priority_score, confidence, sub_scores） |
| **Phase** | P0 |

## C5: Action Classifier

| 項目 | 内容 |
|---|---|
| **責務** | 分類判定（報告/共有/相談/エスカレーション/保留/通知不要）。優先順位付きフォールスルー。副分類（evidence/reason tags）の付与。時間経過による自動昇格 |
| **入力** | ScoredItem[] + 設定 JSON（閾値、昇格ルール） |
| **出力** | ClassifiedAction[]（主分類, 副分類, evidence, reason_tags） |
| **Phase** | P0（分類）/ P1b（自動昇格） |

## C6: Action Router

| 項目 | 内容 |
|---|---|
| **責務** | 推奨宛先の決定。Decision Owner / Decision Deadline の算出。block_resolution_power による解消キーパーソンの特定 |
| **入力** | ClassifiedAction[] + ContextPacket（roles, dependency_graph） |
| **出力** | RoutedAction[]（recommended_recipients, decision_owner, decision_deadline, block_resolution_power） |
| **Phase** | P1a |

## C7: Escalation Package Builder

| 項目 | 内容 |
|---|---|
| **責務** | エスカレーション候補に対して 7 項目の意思決定パッケージを構築 |
| **入力** | RoutedAction（エスカレーション分類のもの）+ ContextPacket |
| **出力** | EscalationPackage（what_happened, impact, deadline, owner, options, recommendation, neglect_scenario） |
| **Phase** | P1a |

## C8: Message Generator

| 項目 | 内容 |
|---|---|
| **責務** | LLM（Bedrock）で自然な日本語文面を生成。Anti-Blame Design 準拠。Fallback 時はテンプレートベース |
| **デプロイ先** | Lambda B（Bedrock 呼び出し用） |
| **入力** | RoutedAction or EscalationPackage |
| **出力** | GeneratedMessage（text, is_fallback） |
| **Phase** | P1a |

## C9: Decision Wait Detector

| 項目 | 内容 |
|---|---|
| **責務** | 会話ログからの判断待ち検出。P0 はキーワードベース、P1a で Bedrock 補強 |
| **デプロイ先** | P0: Lambda A 内（キーワード）/ P1a: Lambda B（Bedrock） |
| **入力** | Conversation[] |
| **出力** | DecisionSignal[]（decision_required, decision_age_days, option_count_detected, ambiguity_signal） |
| **Phase** | P0（キーワード）/ P1a（Bedrock） |

## C10: PM Dashboard（フロントエンド）

| 項目 | 内容 |
|---|---|
| **責務** | PM Action Queue の表示。フィルタ、ソート、詳細表示、Escalation Package 表示、文面コピー |
| **技術** | React（Vite SPA） |
| **Phase** | P0（Queue 表示）/ P1a（Escalation Package、文面） |

## C11: Member View（フロントエンド）

| 項目 | 内容 |
|---|---|
| **責務** | 担当者ビュー。タブ切り替え。担当者ドロップダウンで切り替え（認証なし） |
| **技術** | React（Vite SPA）— C10 と同一アプリ内のタブ |
| **Phase** | P1b |

## C12: Chat Interface（フロントエンド）

| 項目 | 内容 |
|---|---|
| **責務** | コンテキスト付きチャット。Action Queue の判定結果について質問可能 |
| **技術** | React（Vite SPA）— C10 と同一アプリ内のパネル |
| **Phase** | Phase 2 |

## C13: Config Loader

| 項目 | 内容 |
|---|---|
| **責務** | JSON 設定ファイル（重み、閾値、昇格ルール、通知方針）の読み込みと検証 |
| **入力** | S3 上の設定 JSON |
| **出力** | Config オブジェクト |
| **Phase** | P0（デフォルト設定をコード内に持ち、外部 JSON は optional。S3 の設定ファイルが存在すれば読み込んで override する） |
