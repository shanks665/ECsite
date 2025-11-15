#!/bin/bash

echo "======================================"
echo "ECサイト・マイクロサービス セットアップ"
echo "======================================"

# 色定義
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Dockerが起動しているか確認
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}Error: Docker is not running. Please start Docker Desktop.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Docker is running${NC}"

# Docker Composeでインフラを起動
echo -e "\n${YELLOW}Starting infrastructure services...${NC}"
docker-compose up -d

echo -e "\n${YELLOW}Waiting for services to be healthy...${NC}"
sleep 30

# サービスの状態確認
echo -e "\n${YELLOW}Checking service health...${NC}"
docker-compose ps

echo -e "\n${GREEN}======================================"
echo "セットアップ完了！"
echo "======================================${NC}"

echo -e "\n${YELLOW}利用可能なサービス:${NC}"
echo "• PostgreSQL (User DB):    localhost:5432"
echo "• PostgreSQL (Product DB): localhost:5433"
echo "• PostgreSQL (Order DB):   localhost:5434"
echo "• Redis:                   localhost:6379"
echo "• RabbitMQ:                localhost:5672"
echo "• RabbitMQ Management UI:  http://localhost:15672 (admin/admin)"
echo "• pgAdmin:                 http://localhost:5050 (admin@example.com/admin)"

echo -e "\n${YELLOW}各サービスを起動してください:${NC}"
echo "cd user-service && mvn spring-boot:run"
echo "cd product-service && mvn spring-boot:run"
echo "cd order-service && mvn spring-boot:run"
echo "cd api-gateway && mvn spring-boot:run"

echo -e "\n${YELLOW}または、すべてDockerで起動:${NC}"
echo "docker-compose -f docker-compose.full.yml up --build"

echo -e "\n${GREEN}APIエンドポイント:${NC}"
echo "• API Gateway:      http://localhost:8080"
echo "• User Service:     http://localhost:8081"
echo "• Product Service:  http://localhost:8082"
echo "• Order Service:    http://localhost:8083"

echo -e "\n${YELLOW}ヘルスチェック:${NC}"
echo "curl http://localhost:8080/actuator/health"
