#!/bin/bash

# API テストスクリプト

API_URL="http://localhost:8080"

echo "======================================"
echo "API テスト開始"
echo "======================================"

# 1. ユーザー登録
echo -e "\n1. ユーザー登録"
REGISTER_RESPONSE=$(curl -s -X POST ${API_URL}/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "firstName": "太郎",
    "lastName": "山田"
  }')

echo "$REGISTER_RESPONSE" | jq .

# トークンを取得
TOKEN=$(echo "$REGISTER_RESPONSE" | jq -r '.token')
echo "取得したトークン: $TOKEN"

# 2. ログイン
echo -e "\n2. ログイン"
LOGIN_RESPONSE=$(curl -s -X POST ${API_URL}/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }')

echo "$LOGIN_RESPONSE" | jq .

# 3. プロフィール取得
echo -e "\n3. プロフィール取得 (認証あり)"
curl -s -X GET ${API_URL}/api/users/me \
  -H "Authorization: Bearer $TOKEN" | jq .

# 4. 商品登録
echo -e "\n4. 商品登録"
PRODUCT1=$(curl -s -X POST ${API_URL}/api/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "ノートPC",
    "description": "高性能ノートパソコン",
    "price": 150000,
    "stock": 10,
    "category": "electronics",
    "brand": "Tech Brand"
  }')

echo "$PRODUCT1" | jq .
PRODUCT1_ID=$(echo "$PRODUCT1" | jq -r '.id')

PRODUCT2=$(curl -s -X POST ${API_URL}/api/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "マウス",
    "description": "ワイヤレスマウス",
    "price": 3000,
    "stock": 50,
    "category": "electronics",
    "brand": "Tech Brand"
  }')

echo "$PRODUCT2" | jq .
PRODUCT2_ID=$(echo "$PRODUCT2" | jq -r '.id')

# 5. 商品一覧取得
echo -e "\n5. 商品一覧取得"
curl -s -X GET "${API_URL}/api/products?page=0&size=10" | jq .

# 6. 商品詳細取得（キャッシュテスト）
echo -e "\n6. 商品詳細取得 - 1回目 (DB取得)"
curl -s -X GET ${API_URL}/api/products/${PRODUCT1_ID} | jq .

echo -e "\n7. 商品詳細取得 - 2回目 (キャッシュ取得)"
curl -s -X GET ${API_URL}/api/products/${PRODUCT1_ID} | jq .

# 8. 注文作成
USER_ID=$(echo "$REGISTER_RESPONSE" | jq -r '.userId')
echo -e "\n8. 注文作成"
ORDER_RESPONSE=$(curl -s -X POST ${API_URL}/api/orders \
  -H "Content-Type: application/json" \
  -d "{
    \"userId\": ${USER_ID},
    \"items\": [
      {
        \"productId\": ${PRODUCT1_ID},
        \"quantity\": 1
      },
      {
        \"productId\": ${PRODUCT2_ID},
        \"quantity\": 2
      }
    ],
    \"shippingAddress\": \"東京都渋谷区1-2-3\"
  }")

echo "$ORDER_RESPONSE" | jq .
ORDER_ID=$(echo "$ORDER_RESPONSE" | jq -r '.id')

# 9. 注文詳細取得
echo -e "\n9. 注文詳細取得"
curl -s -X GET ${API_URL}/api/orders/${ORDER_ID} | jq .

# 10. ユーザーの注文履歴取得
echo -e "\n10. ユーザーの注文履歴"
curl -s -X GET "${API_URL}/api/orders/user/${USER_ID}" | jq .

# 11. 商品検索
echo -e "\n11. 商品検索 (keyword: ノート)"
curl -s -X GET "${API_URL}/api/products/search?keyword=ノート" | jq .

# 12. 注文ステータス更新
echo -e "\n12. 注文ステータス更新"
curl -s -X PUT "${API_URL}/api/orders/${ORDER_ID}/status?status=CONFIRMED" | jq .

echo -e "\n======================================"
echo "API テスト完了"
echo "======================================"

echo -e "\nRabbitMQ Management UI で非同期メッセージを確認:"
echo "http://localhost:15672 (admin/admin)"
