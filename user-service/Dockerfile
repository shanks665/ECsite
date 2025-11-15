FROM eclipse-temurin:17-jdk AS build

WORKDIR /app

# Mavenラッパーとpom.xmlをコピー
COPY mvnw .
COPY .mvn .mvn
COPY pom.xml .

# 依存関係をダウンロード（キャッシュ利用）
RUN ./mvnw dependency:go-offline -B

# ソースコードをコピー
COPY src src

# ビルド
RUN ./mvnw package -DskipTests

# 実行用イメージ
FROM eclipse-temurin:17-jre

WORKDIR /app

# ビルドされたJARをコピー
COPY --from=build /app/target/*.jar app.jar

# ヘルスチェック
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8081/actuator/health || exit 1

EXPOSE 8081

ENTRYPOINT ["java", "-jar", "app.jar"]
