#!/bin/bash
set -e

echo "1. .env 환경 변수 로드 중..."
if [ -f .env ]; then
  export $(grep -v '^#' .env | xargs)
else
  echo ".env 파일이 존재하지 않습니다."
  exit 1
fi

echo "2. Docker Compose 컨테이너(PostgreSQL, Redis, Kafka) 실행 중..."
docker compose up -d

echo "3. 기존 실행 중인 애플리케이션 종료 중..."
pkill -f "simple-sns" || true

echo "3-1. Redis 캐시 초기화 중..."
docker exec -i simple-sns-redis redis-cli FLUSHALL

echo "4. Gradle 빌드 진행 중..."
#./gradlew clean bootJar -x test
# 변경 (프론트엔드 설치/빌드 건너뛰기)
./gradlew bootJar -x test -x npmInstall -x npmBuild

echo "5. 애플리케이션 실행 중..."
JAR_PATH=$(find build/libs -name "*.jar" ! -name "*-plain.jar" | head -n 1)

if [ -z "$JAR_PATH" ]; then
  echo "빌드된 JAR 파일을 찾을 수 없습니다."
  exit 1
fi

nohup java -jar "$JAR_PATH" > app.log 2>&1 &
echo "애플리케이션이 백그라운드에서 시작되었습니다. (로그 확인: tail -f app.log)"
