# AWSデプロイガイド

本格的なAWSインフラストラクチャをTerraformで構築します。

## 📋 前提条件

### 1. AWSアカウント
- [ ] AWSアカウント作成済み
- [ ] クレジットカード登録済み

### 2. ツールインストール
```bash
# Terraform
brew install terraform

# AWS CLI
brew install awscli

# eksctl
brew tap weaveworks/tap
brew install weaveworks/tap/eksctl

# kubectl
brew install kubectl
```

### 3. AWS認証情報設定
```bash
aws configure
# AWS Access Key ID: YOUR_ACCESS_KEY
# AWS Secret Access Key: YOUR_SECRET_KEY
# Default region name: ap-northeast-1
# Default output format: json
```

---

## 🚀 デプロイ手順

### Phase 1: Terraformでインフラ構築

#### Step 1: 設定ファイル準備

```bash
cd infrastructure/terraform

# terraform.tfvarsファイル作成
cp terraform.tfvars.example terraform.tfvars

# エディタで編集
vim terraform.tfvars
```

**重要**: `db_password`を強力なパスワードに変更！

#### Step 2: Terraform初期化

```bash
terraform init
```

#### Step 3: プランを確認

```bash
terraform plan
```

以下のリソースが作成されます：
- VPC + Subnets × 2 AZ
- NAT Gateway × 2
- RDS PostgreSQL × 4 (user, product, order, inventory)
- ElastiCache Redis クラスタ
- ECS Cluster + Fargate
- Application Load Balancer
- SQS Queues × 3

#### Step 4: インフラ構築実行

```bash
terraform apply

# 確認後 "yes" を入力
```

**所要時間**: 約15-20分

#### Step 5: 出力確認

```bash
terraform output
```

重要な出力:
- ALB DNS名
- RDS エンドポイント
- Redis エンドポイント

---

### Phase 2: Dockerイメージをビルド・プッシュ

#### Step 1: ECRリポジトリ作成

```bash
aws ecr create-repository --repository-name ecommerce/user-service
aws ecr create-repository --repository-name ecommerce/product-service
aws ecr create-repository --repository-name ecommerce/order-service
aws ecr create-repository --repository-name ecommerce/inventory-service
aws ecr create-repository --repository-name ecommerce/api-gateway
```

#### Step 2: ECRログイン

```bash
aws ecr get-login-password --region ap-northeast-1 | \
docker login --username AWS --password-stdin \
123456789012.dkr.ecr.ap-northeast-1.amazonaws.com
```

**注**: `123456789012`はあなたのAWSアカウントIDに置き換え

#### Step 3: イメージビルド・プッシュ

```bash
# User Service
cd user-service
docker build -t ecommerce/user-service .
docker tag ecommerce/user-service:latest \
  123456789012.dkr.ecr.ap-northeast-1.amazonaws.com/ecommerce/user-service:latest
docker push 123456789012.dkr.ecr.ap-northeast-1.amazonaws.com/ecommerce/user-service:latest

# 他のサービスも同様に実行
```

---

### Phase 3: ECS サービスデプロイ

#### Step 1: タスク定義を更新

Terraformで作成されたタスク定義を、実際のECRイメージURLに更新:

```bash
# ECS CLIまたはAWS Consoleで更新
```

#### Step 2: サービス起動

AWS Consoleから、または:

```bash
aws ecs update-service \
  --cluster ecommerce-dev-cluster \
  --service ecommerce-dev-user-service \
  --force-new-deployment
```

---

### Phase 4: データベース初期化

#### Step 1: Bastionホスト経由でRDSに接続

```bash
# SSMセッションマネージャーまたはEC2 Bastionホスト
psql -h <RDS_ENDPOINT> -U postgres -d userdb
```

#### Step 2: スキーマ作成

Spring Bootアプリケーションが自動でテーブルを作成しますが、
手動で作成する場合:

```sql
-- User DB
CREATE DATABASE userdb;

-- Product DB
CREATE DATABASE productdb;

-- Order DB
CREATE DATABASE orderdb;

-- Inventory DB
CREATE DATABASE inventorydb;
```

---

### Phase 5: 動作確認

#### ALB経由でアクセス

```bash
# ALB DNS名を取得
ALB_DNS=$(terraform output -raw alb_dns_name)

# ヘルスチェック
curl http://$ALB_DNS/api/auth/health

# ユーザー登録
curl -X POST http://$ALB_DNS/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "firstName": "太郎",
    "lastName": "山田"
  }'
```

---

## 💰 コスト見積もり

### 開発環境 (dev)
| リソース | タイプ | 月額費用 |
|---------|-------|----------|
| RDS (×4) | db.t3.micro | $55 |
| ElastiCache | cache.t3.micro | $15 |
| NAT Gateway (×2) | - | $65 |
| ECS Fargate | 2 vCPU, 4GB | $30 |
| ALB | - | $20 |
| **合計** | | **$185/月** |

### 本番環境 (prod)
| リソース | タイプ | 月額費用 |
|---------|-------|----------|
| RDS (×4) | db.t3.small | $120 |
| ElastiCache | cache.t3.small | $50 |
| NAT Gateway (×2) | - | $65 |
| ECS Fargate | 4 vCPU, 8GB | $120 |
| ALB | - | $30 |
| Route53 | - | $1 |
| ACM (SSL) | - | 無料 |
| **合計** | | **$386/月** |

---

## 🛡️ セキュリティチェックリスト

- [ ] RDSパスワードを強力なものに変更
- [ ] VPCフローログ有効化
- [ ] CloudTrail有効化
- [ ] GuardDuty有効化
- [ ] RDS暗号化有効（デフォルトで有効）
- [ ] ElastiCache暗号化有効（デフォルトで有効）
- [ ] IAMロール最小権限
- [ ] セキュリティグループを最小限に

---

## 🔧 トラブルシューティング

### エラー: リソース制限

```
Error: Error creating DB Instance: DBInstanceQuotaExceeded
```

**解決**: AWSサポートに連絡してRDSインスタンス制限を増やす

### エラー: NAT Gateway作成失敗

```
Error: Error creating NAT Gateway: NatGatewayLimitExceeded
```

**解決**: AWSサポートに連絡してNAT Gateway制限を増やす

### コスト削減

**開発時のみ起動**:
```bash
# 停止
terraform destroy

# 再起動
terraform apply
```

---

## 🗑️ 削除方法

### 全リソースを削除

```bash
cd infrastructure/terraform

# 警告: すべてのデータが削除されます
terraform destroy

# 確認後 "yes" を入力
```

**注意**: 
- 本番環境では絶対に実行しないでください
- RDSのスナップショットは自動で作成されます（prod環境）

---

## 📚 参考資料

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS ECS Best Practices](https://docs.aws.amazon.com/AmazonECS/latest/bestpracticesguide/intro.html)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)

---

**これでAWSへの本格デプロイが可能になりました！** 🚀
