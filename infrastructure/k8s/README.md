# Kubernetes デプロイメント設定

## 前提条件

- kubectl インストール済み
- AWS CLI設定済み
- EKSクラスタ作成済み

## EKSクラスタ作成

```bash
# eksctlでクラスタ作成
eksctl create cluster \
  --name ecommerce-cluster \
  --region ap-northeast-1 \
  --nodegroup-name standard-workers \
  --node-type t3.medium \
  --nodes 2 \
  --nodes-min 1 \
  --nodes-max 4 \
  --managed

# kubeconfigを更新
aws eks update-kubeconfig --name ecommerce-cluster --region ap-northeast-1
```

## シークレット作成

```bash
# データベース認証情報
kubectl create secret generic db-secrets \
  --from-literal=user-db-url='jdbc:postgresql://your-rds-endpoint:5432/userdb' \
  --from-literal=product-db-url='jdbc:postgresql://your-rds-endpoint:5432/productdb' \
  --from-literal=order-db-url='jdbc:postgresql://your-rds-endpoint:5432/orderdb' \
  --from-literal=db-username='postgres' \
  --from-literal=db-password='your-password'
```

## デプロイ

```bash
# すべてのサービスをデプロイ
kubectl apply -f infrastructure/k8s/deployments/

# 各サービス個別にデプロイ
kubectl apply -f infrastructure/k8s/deployments/user-service.yaml
kubectl apply -f infrastructure/k8s/deployments/product-service.yaml
kubectl apply -f infrastructure/k8s/deployments/order-service.yaml
kubectl apply -f infrastructure/k8s/deployments/api-gateway.yaml
```

## 確認

```bash
# Pod状態確認
kubectl get pods

# Service確認
kubectl get services

# Deployment確認
kubectl get deployments

# ログ確認
kubectl logs -f deployment/user-service

# API Gatewayの外部IP取得
kubectl get service api-gateway
```

## スケーリング

```bash
# 手動スケーリング
kubectl scale deployment user-service --replicas=3

# HPA (Horizontal Pod Autoscaler)
kubectl autoscale deployment user-service \
  --cpu-percent=70 \
  --min=2 \
  --max=10
```

## 更新

```bash
# イメージ更新
kubectl set image deployment/user-service \
  user-service=<ECR_URL>/user-service:v2

# ロールアウト状態確認
kubectl rollout status deployment/user-service

# ロールバック
kubectl rollout undo deployment/user-service
```

## トラブルシューティング

```bash
# Pod詳細確認
kubectl describe pod <pod-name>

# コンテナに接続
kubectl exec -it <pod-name> -- /bin/sh

# リソース使用状況
kubectl top nodes
kubectl top pods
```

## クリーンアップ

```bash
# すべてのリソース削除
kubectl delete -f infrastructure/k8s/deployments/

# クラスタ削除
eksctl delete cluster --name ecommerce-cluster --region ap-northeast-1
```

## コスト最適化

- **Spot Instances**: 開発環境で使用
- **Fargate**: サーバーレスコンテナ実行
- **Auto Scaling**: 需要に応じた自動スケール
- **リソースリクエスト最適化**: CPU/メモリの適切な設定
