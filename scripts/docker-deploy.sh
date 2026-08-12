#!/bin/sh
set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
COMPOSE_FILE=${COMPOSE_FILE:-"$ROOT_DIR/docker-compose.yml"}
ENV_FILE=${ENV_FILE:-"$ROOT_DIR/backend/.env"}
CADDY_CONFIG=${CADDY_CONFIG:-/etc/caddy/Caddyfile}
RAG_AGENT_DOMAIN=${RAG_AGENT_DOMAIN:-rax.986889.xyz}

if [ ! -f "$ENV_FILE" ]; then
  echo "缺少运行配置: $ENV_FILE" >&2
  exit 1
fi

echo "构建并启动 Docker 服务..."
BUILDX_VERSION=$(docker buildx version 2>/dev/null | sed -n 's/.*v\([0-9][0-9.]*\).*/\1/p' | head -n 1 || true)
MIN_BUILDX_VERSION=$(printf '%s\n' "0.17.0" "$BUILDX_VERSION" | sort -V | head -n 1)

if [ -n "$BUILDX_VERSION" ] && [ "$MIN_BUILDX_VERSION" = "0.17.0" ]; then
  docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d --build
else
  echo "当前 Buildx ${BUILDX_VERSION:-不可用}，使用兼容旧版 Docker 的构建方式" >&2
  DOCKER_BUILDKIT=0 docker build \
    -t rag-agent-local-backend:local \
    -f "$ROOT_DIR/backend/Dockerfile" \
    "$ROOT_DIR/backend"
  DOCKER_BUILDKIT=0 docker build \
    -t rag-agent-local-web:local \
    -f "$ROOT_DIR/front/rag_front/Dockerfile" \
    "$ROOT_DIR/front/rag_front"
  docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d
fi

API_ENDPOINT=$(docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" port backend 8001)
WEB_ENDPOINT=$(docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" port web 80)
API_PORT=${API_ENDPOINT##*:}
WEB_PORT=${WEB_ENDPOINT##*:}

case "$API_PORT:$WEB_PORT" in
  *[!0-9:]* | *: | :*)
    echo "无法解析 Docker 随机端口: backend=$API_ENDPOINT web=$WEB_ENDPOINT" >&2
    exit 1
    ;;
esac

echo "等待应用健康检查..."
attempt=0
while [ "$attempt" -lt 60 ]; do
  if curl -fsS "http://127.0.0.1:$API_PORT/health" | grep -q '"ok":true' \
    && curl -fsS "http://127.0.0.1:$WEB_PORT/" >/dev/null; then
    break
  fi
  attempt=$((attempt + 1))
  sleep 2
done

if [ "$attempt" -ge 60 ]; then
  echo "应用健康检查超时" >&2
  docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" ps
  exit 1
fi

if [ ! -f "$CADDY_CONFIG" ]; then
  echo "Caddy 配置不存在，已启动 Docker，但未更新反代: $CADDY_CONFIG" >&2
  echo "backend localhost port: $API_PORT"
  echo "web localhost port: $WEB_PORT"
  exit 0
fi

TMP_CONFIG=$(mktemp)
BACKUP_CONFIG="${CADDY_CONFIG}.bak.$(date +%Y%m%d%H%M%S)"
trap 'rm -f "$TMP_CONFIG"' EXIT
cp "$CADDY_CONFIG" "$BACKUP_CONFIG"

awk -v domain="$RAG_AGENT_DOMAIN" -v api_port="$API_PORT" -v web_port="$WEB_PORT" '
  BEGIN { skip = 0 }
  /^# BEGIN RAG AGENT XDCLASS/ { skip = 1; next }
  /^# END RAG AGENT XDCLASS/ { skip = 0; next }
  !skip { print }
  END {
    print ""
    print "# BEGIN RAG AGENT XDCLASS"
    print domain " {"
    print "    encode gzip zstd"
    print ""
    print "    @backend path /api/v1 /api/v1/* /health"
    print "    handle @backend {"
    print "        reverse_proxy 127.0.0.1:" api_port
    print "    }"
    print ""
    print "    handle {"
    print "        reverse_proxy 127.0.0.1:" web_port " {"
    print "            header_up Host 127.0.0.1:" web_port
    print "        }"
    print "    }"
    print "}"
    print "# END RAG AGENT XDCLASS"
  }
' "$CADDY_CONFIG" > "$TMP_CONFIG"

caddy validate --config "$TMP_CONFIG" --adapter caddyfile >/dev/null
install -o root -g root -m 0644 "$TMP_CONFIG" "$CADDY_CONFIG"
caddy reload --config "$CADDY_CONFIG" --adapter caddyfile >/dev/null

echo "Docker 部署完成"
echo "domain: https://$RAG_AGENT_DOMAIN"
echo "backend localhost port: $API_PORT"
echo "web localhost port: $WEB_PORT"
echo "Caddy backup: $BACKUP_CONFIG"
