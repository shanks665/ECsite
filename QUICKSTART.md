# クイックスタート

## 1. ローカル開発環境セットアップ（5分）

### インフラ起動

```bash
# 実行権限付与
chmod +x setup.sh test-api.sh

# Docker Composeでインフラ起動
./setup.sh

# または手動で
docker-compose up -d
```

**起動するサービス**:
- PostgreSQL × 3 (User, Product, Order DB)
- Redis (キャッシュ)
- RabbitMQ (メッセージキュー)
- pgAdmin (DB管理ツール)

### 各マイクロサービス起動

**ターミナル1: User Service**
```bash
cd user-service
./mvnw spring-boot:run
```

**ターミナル2: Product Service**
```bash
cd product-service
./mvnw spring-boot:run
```

**ターミナル3: Order Service**
```bash
cd order-service
./mvnw spring-boot:run
```

**ターミナル4: API Gateway**
```bash
cd api-gateway
./mvnw spring-boot:run
```

### または全てDockerで起動

```bash
docker-compose -f docker-compose.full.yml up --build
```

## 2. API動作確認（3分）

### 自動テスト実行

```bash
./test-api.sh
```

### 手動テスト

#### ① ユーザー登録
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "firstName": "太郎",
    "lastName": "山田"
  }'
```

**レスポンス例**:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "userId": 1,
  "username": "testuser",
  "email": "test@example.com",
  "role": "USER"
}
```

#### ② 商品登録
```bash
curl -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "ノートPC",
    "description": "高性能ノートパソコン",
    "price": 150000,
    "stock": 10,
    "category": "electronics"
  }'
```

#### ③ 商品一覧取得
```bash
curl http://localhost:8080/api/products
```

#### ④ 注文作成（要認証）
```bash
TOKEN="your-jwt-token-here"

curl -X POST http://localhost:8080/api/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "userId": 1,
    "items": [
      {"productId": 1, "quantity": 2}
    ],
    "shippingAddress": "東京都渋谷区1-2-3"
  }'
```

## 3. 管理画面アクセス

### RabbitMQ Management UI
- URL: http://localhost:15672
- ユーザー: `admin`
- パスワード: `admin`
- **確認項目**: Queuesタブで`order.created`キューを確認

### pgAdmin (データベース管理)
- URL: http://localhost:5050
- Email: `admin@example.com`
- パスワード: `admin`

**接続設定**:
- Host: `user-db` (Dockerの場合) または `localhost`
- Port: 5432
- Database: `userdb`, `productdb`, `orderdb`
- Username: `postgres`
- Password: `postgres`

### Redis CLI
```bash
# Redis接続
docker exec -it redis redis-cli

# キャッシュ確認
KEYS *
GET "products::1"
```

## 4. ヘルスチェック

```bash
# 全サービスのヘルスチェック
curl http://localhost:8080/actuator/health  # API Gateway
curl http://localhost:8081/actuator/health  # User Service
curl http://localhost:8082/actuator/health  # Product Service
curl http://localhost:8083/actuator/health  # Order Service

# Prometheusメトリクス
curl http://localhost:8081/actuator/prometheus
```

## 5. AWS デプロイ準備（AWSアカウント作成後）

### Terraform でインフラ構築

```bash
cd infrastructure/terraform

# AWS認証情報設定
export AWS_ACCESS_KEY_ID="your-key"
export AWS_SECRET_ACCESS_KEY="your-secret"

# 初期化
terraform init

# プラン確認
terraform plan

# 適用（注意: 課金が発生します）
terraform apply
```

### ECRにイメージをプッシュ

```bash
# ECR ログイン
aws ecr get-login-password --region ap-northeast-1 | \
  docker login --username AWS --password-stdin \
  <account-id>.dkr.ecr.ap-northeast-1.amazonaws.com

# イメージビルド & プッシュ
docker build -t user-service ./user-service
docker tag user-service:latest \
  <account-id>.dkr.ecr.ap-northeast-1.amazonaws.com/user-service:latest
docker push <account-id>.dkr.ecr.ap-northeast-1.amazonaws.com/user-service:latest

# 他のサービスも同様に実施
```

### EKS デプロイ

```bash
# EKSクラスタ作成
eksctl create cluster -f infrastructure/k8s/cluster.yaml

# デプロイ
kubectl apply -f infrastructure/k8s/deployments/

# 状態確認
kubectl get pods
kubectl get services
```

## 6. トラブルシューティング

### サービスが起動しない

```bash
# ログ確認
docker-compose logs user-service

# ポート競合確認
lsof -i :8080
lsof -i :8081
```

### データベース接続エラー

```bash
# コンテナ起動確認
docker ps

# PostgreSQL接続テスト
docker exec -it user-db psql -U postgres -d userdb
```

### ビルドエラー

```bash
# Maven クリーンビルド
cd user-service
./mvnw clean install -DskipTests
```

## 7. 次のステップ

### 機能追加アイデア
- [ ] フロントエンド (React/Next.js)
- [ ] 決済連携 (Stripe)
- [ ] メール通知
- [ ] 在庫管理の改善
- [ ] レコメンド機能
- [ ] レビュー・評価機能

### 技術的改善
- [ ] gRPC サービス間通信
- [ ] GraphQL API
- [ ] Event Sourcing + CQRS
- [ ] Service Mesh (Istio)
- [ ] サーキットブレーカー強化

### DevOps
- [ ] GitHub Actions CI/CD完成
- [ ] Datadog/New Relic 監視
- [ ] ログ集約 (ELK Stack)
- [ ] セキュリティスキャン

## 参考リンク

- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/)

## サポート

問題が発生した場合:
1. README.md を確認
2. ログを確認 (`docker-compose logs`)
3. GitHub Issues で質問

---

**開発を楽しんでください！** 🚀
