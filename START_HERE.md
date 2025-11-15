# 🚀 ECサイト・マイクロサービス - スタートガイド

## ✅ 完成したもの

本格的なマイクロサービスアーキテクチャのECサイトバックエンドが完成しました！

### 📦 サービス構成

1. **User Service (8081)** - ユーザー認証・管理
   - JWT認証
   - ユーザー登録・ログイン
   - Spring Security

2. **Product Service (8082)** - 商品管理
   - CRUD操作
   - **Redis キャッシュ**
   - 検索・フィルタリング

3. **Order Service (8083)** - 注文管理
   - 注文作成・管理
   - **RabbitMQ 非同期処理**
   - サービス間通信（WebClient）

4. **API Gateway (8080)** - 統合エントリーポイント
   - ルーティング
   - サーキットブレーカー
   - CORS設定

### 🛠 技術スタック

**バックエンド**
- ✅ Java 17
- ✅ Spring Boot 3.2
- ✅ Spring Cloud Gateway
- ✅ Spring Security + JWT
- ✅ Spring Data JPA
- ✅ Spring AMQP (RabbitMQ)

**データベース・キャッシュ**
- ✅ PostgreSQL × 3 (User/Product/Order DB)
- ✅ Redis (キャッシュ)
- ✅ RabbitMQ (メッセージキュー)

**インフラ (AWS準備完了)**
- ✅ Terraform (IaC)
- ✅ Kubernetes (EKS)
- ✅ Docker + Docker Compose
- ✅ GitHub Actions (CI/CD)

### 📂 プロジェクト構造

```
java2/
├── user-service/          # ユーザー管理サービス
├── product-service/       # 商品管理サービス
├── order-service/         # 注文管理サービス
├── api-gateway/           # APIゲートウェイ
├── infrastructure/
│   ├── terraform/         # AWS インフラ定義
│   └── k8s/              # Kubernetes マニフェスト
├── docker-compose.yml     # ローカル開発用
├── docker-compose.full.yml # 全サービスDocker化
├── setup.sh              # セットアップスクリプト
├── test-api.sh           # APIテストスクリプト
├── README.md             # 詳細ドキュメント
├── QUICKSTART.md         # クイックスタート
└── START_HERE.md         # このファイル
```

---

## 🎯 今すぐ始める（3ステップ）

### ステップ 1: Docker Desktop インストール

**まだインストールしていない場合:**

```bash
# macOS
brew install --cask docker

# または公式サイトからダウンロード
# https://www.docker.com/products/docker-desktop
```

Docker Desktopを起動してください。

### ステップ 2: インフラ起動（1分）

```bash
cd /Users/yamada/Downloads/java2

# インフラを起動
docker compose up -d

# 状態確認
docker compose ps
```

**起動するもの:**
- PostgreSQL × 3
- Redis
- RabbitMQ
- pgAdmin (DB管理UI)

### ステップ 3: サービス起動（5分）

**オプション A: 個別起動（開発推奨）**

```bash
# ターミナル1
cd user-service
./mvnw spring-boot:run

# ターミナル2
cd product-service
./mvnw spring-boot:run

# ターミナル3
cd order-service
./mvnw spring-boot:run

# ターミナル4
cd api-gateway
./mvnw spring-boot:run
```

**オプション B: 全てDocker起動**

```bash
docker compose -f docker-compose.full.yml up --build
```

---

## 🧪 動作確認（2分）

### 自動テスト実行

```bash
./test-api.sh
```

### 手動テスト

```bash
# 1. ユーザー登録
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
  }'

# 2. 商品登録
curl -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "ノートPC",
    "price": 150000,
    "stock": 10,
    "category": "electronics"
  }'

# 3. 商品一覧
curl http://localhost:8080/api/products
```

### 管理画面

- **RabbitMQ**: http://localhost:15672 (admin/admin)
- **pgAdmin**: http://localhost:5050 (admin@example.com/admin)

---

## 📚 ドキュメント

- **[README.md](./README.md)** - 完全なドキュメント
- **[QUICKSTART.md](./QUICKSTART.md)** - クイックスタートガイド
- **[infrastructure/terraform/README.md](./infrastructure/terraform/README.md)** - Terraform ガイド
- **[infrastructure/k8s/README.md](./infrastructure/k8s/README.md)** - Kubernetes ガイド

---

## 🌟 主要機能

### ✅ 実装済み機能

- [x] JWT認証・認可
- [x] ユーザー登録・ログイン
- [x] 商品CRUD
- [x] Redisキャッシュ
- [x] 注文作成・管理
- [x] RabbitMQ非同期処理
- [x] API Gateway ルーティング
- [x] ヘルスチェック (Actuator)
- [x] Prometheus メトリクス
- [x] Docker化
- [x] Kubernetes対応
- [x] Terraform (AWS IaC)
- [x] CI/CD (GitHub Actions)

### 🔜 拡張アイデア

- [ ] フロントエンド (React/Next.js)
- [ ] 決済連携 (Stripe)
- [ ] 在庫管理強化
- [ ] レコメンド機能 (AI/ML)
- [ ] レビュー・評価
- [ ] メール通知
- [ ] 画像アップロード (S3)

---

## 🚀 AWS デプロイ (後で実行)

### 必要なもの
1. **AWSアカウント** (無料枠あり)
2. **AWS CLI** インストール
3. **kubectl** & **eksctl** インストール

### デプロイ手順

```bash
# 1. AWS認証情報設定
aws configure

# 2. Terraformでインフラ構築
cd infrastructure/terraform
terraform init
terraform apply

# 3. EKSクラスタ作成
eksctl create cluster -f ../k8s/cluster.yaml

# 4. デプロイ
kubectl apply -f ../k8s/deployments/
```

**コスト見積もり**: 開発環境で約 $110-200/月

---

## 💡 ポートフォリオポイント

### このプロジェクトでアピールできること

✅ **マイクロサービス設計** - 4つの独立したサービス  
✅ **認証・セキュリティ** - JWT, Spring Security  
✅ **キャッシュ戦略** - Redis活用  
✅ **非同期処理** - RabbitMQ メッセージング  
✅ **API Gateway** - Spring Cloud Gateway  
✅ **コンテナ化** - Docker, Docker Compose  
✅ **オーケストレーション** - Kubernetes (EKS)  
✅ **IaC** - Terraform  
✅ **CI/CD** - GitHub Actions  
✅ **監視** - Actuator, Prometheus  
✅ **データベース設計** - PostgreSQL, 正規化  
✅ **RESTful API** - ベストプラクティス  

### 技術面接での説明例

> 「マイクロサービスアーキテクチャでECサイトを構築しました。
> User, Product, Orderの3つのサービスに分離し、
> Redisでキャッシュ、RabbitMQで非同期処理を実装しています。
> AWSのEKS上にTerraformでインフラを構築し、
> GitHub ActionsでCI/CDパイプラインを自動化しました。」

---

## 🆘 トラブルシューティング

### Dockerが起動しない
```bash
# Docker Desktop起動確認
docker info

# 起動していない場合は手動で起動
open /Applications/Docker.app
```

### ポート競合
```bash
# ポート使用確認
lsof -i :8080

# プロセス終了
kill -9 <PID>
```

### ビルドエラー
```bash
# Mavenクリーン
cd user-service
./mvnw clean install
```

---

## 📞 サポート

**質問・問題がある場合:**
1. README.md を確認
2. ログを確認: `docker compose logs <service-name>`
3. GitHub Issuesで質問（GitHubにプッシュ後）

---

## 🎓 学習リソース

- [Spring Boot 公式](https://spring.io/projects/spring-boot)
- [Docker 公式](https://docs.docker.com/)
- [Kubernetes 公式](https://kubernetes.io/docs/)
- [AWS EKS ドキュメント](https://docs.aws.amazon.com/eks/)
- [Terraform Registry](https://registry.terraform.io/)

---

## 🎉 次のステップ

1. **ローカルで動作確認** ✅
2. **GitHubにプッシュ** 📤
3. **AWSアカウント作成** ☁️
4. **AWSデプロイ** 🚀
5. **フロントエンド追加** 💻
6. **ポートフォリオサイトに掲載** 🌟

---

**素晴らしいポートフォリオプロジェクトの完成です！** 🎊

このプロジェクトは**Sierでも評価される本格的なアーキテクチャ**です。
自信を持って技術面接でアピールしてください！

**Happy Coding! 🚀**
