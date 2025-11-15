# Terraform AWS インフラ設定

## 前提条件

- Terraform 1.0以上
- AWS CLI設定済み
- 適切なIAM権限

## 初期セットアップ

```bash
# Terraform初期化
terraform init

# 設定確認
terraform plan

# インフラ構築
terraform apply

# インフラ削除
terraform destroy
```

## モジュール構成

- **vpc**: VPC, サブネット, インターネットゲートウェイ
- **ecs**: ECSクラスタ, タスク定義, サービス
- **rds**: PostgreSQL RDS (Multi-AZ対応)
- **elasticache**: Redis ElastiCache
- **sqs**: SQSキュー
- **alb**: Application Load Balancer

## 環境変数

```bash
# AWS認証情報
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_REGION="ap-northeast-1"

# または terraform.tfvars に記載
aws_region = "ap-northeast-1"
project_name = "ecommerce"
environment = "dev"
```

## コスト見積もり

**開発環境 (最小構成)**:
- ECS Fargate: $50/月
- RDS t3.micro: $15/月
- ElastiCache t3.micro: $12/月
- ALB: $23/月
- その他: $10/月
**合計: 約$110/月**

**本番環境 (推奨構成)**:
- ECS Fargate (複数タスク): $150/月
- RDS t3.medium Multi-AZ: $120/月
- ElastiCache t3.medium: $60/月
- ALB: $23/月
- その他: $20/月
**合計: 約$370/月**

## セキュリティ

- すべてのデータベースはプライベートサブネットに配置
- セキュリティグループで最小権限のアクセス制御
- Secrets Managerで認証情報を管理
- VPCフローログを有効化

## 注意事項

- **本番環境では必ずMulti-AZ構成を使用**
- **定期的なバックアップを設定**
- **CloudWatchアラームを設定**
- **コスト監視を有効化**
