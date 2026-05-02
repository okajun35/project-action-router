FROM node:20-slim

WORKDIR /app

# Amplify CLI + AWS CLI の依存
RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# AWS CLI v2
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" \
    && unzip awscliv2.zip \
    && ./aws/install \
    && rm -rf aws awscliv2.zip

# npm グローバルツール
RUN npm install -g @aws-amplify/backend-cli

# package.json があればインストール（初回は空でもOK）
COPY package*.json ./
RUN if [ -f package.json ]; then npm install; fi

# ソースコードは volume mount で渡す
# COPY . . は使わない（開発時はホットリロードのため）

EXPOSE 5173

CMD ["bash"]
