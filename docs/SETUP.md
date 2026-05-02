# 開発環境セットアップ

## 前提条件

- Docker Desktop がインストールされていること
- AWS アカウントがあり、`~/.aws/credentials` が設定されていること

## クイックスタート

```bash
# 1. リポジトリをクローン
git clone https://github.com/okajun35/project-action-router.git
cd project-action-router

# 2. Docker コンテナを起動
docker compose up -d

# 3. コンテナに入る
docker compose exec dev bash

# 4. （初回のみ）依存関係をインストール
npm install

# 5. 開発サーバーを起動
npm run dev
# → http://localhost:5173 でアクセス可能

# 6. テストを実行
npm test
```

## コンテナの操作

```bash
# コンテナを起動（バックグラウンド）
docker compose up -d

# コンテナに入る
docker compose exec dev bash

# コンテナを停止
docker compose down

# コンテナを再ビルド（Dockerfile を変更した場合）
docker compose build --no-cache
docker compose up -d
```

## AWS クレデンシャル

ホストマシンの `~/.aws/` ディレクトリがコンテナ内に読み取り専用でマウントされます。

```bash
# ホストで AWS CLI を設定（まだの場合）
aws configure
```

## Amplify Sandbox（ローカル開発）

```bash
# コンテナ内で実行
npx ampx sandbox
```

## ディレクトリ構成

```
project-action-router/
├── amplify/                      ← Amplify バックエンド
│   ├── functions/
│   │   ├── judgment-engine/      ← Unit 1: Core Engine + Routing
│   │   └── ai-generation/        ← Unit 2: AI Generation
│   ├── data/                     ← サンプルデータ
│   └── backend.ts
├── shared/                       ← 共有型定義
│   └── types/
├── src/                          ← Unit 3: Frontend (React Vite SPA)
├── e2e/                          ← E2E テスト
├── aidlc-docs/                   ← AI-DLC ドキュメント
├── Dockerfile
├── compose.yaml
└── package.json
```

## トラブルシューティング

### node_modules が壊れた場合
```bash
docker compose down -v    # ボリュームも削除
docker compose up -d
docker compose exec dev npm install
```

### ポートが使用中の場合
```bash
# 5173 が使われている場合、compose.yaml のポートを変更
ports:
  - "3000:5173"
```
