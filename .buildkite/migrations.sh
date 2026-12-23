#!/usr/bin/env bash
# Alembic migrations round-trip — mirrors the `migrations` job in
# .github/workflows/ci.yaml. Proves the sync driver (psycopg2) works and that
# every migration is reversible: upgrade head -> downgrade base -> upgrade head.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

PG_NAME="gymhero-pg-${BUILDKITE_BUILD_ID:-local}"

cleanup() { docker rm -f "$PG_NAME" >/dev/null 2>&1 || true; }
trap cleanup EXIT

docker run -d --name "$PG_NAME" \
  -e POSTGRES_USER=gymhero \
  -e POSTGRES_PASSWORD=gymhero \
  -e POSTGRES_DB=workout \
  postgres:16-alpine

echo "--- Waiting for postgres to accept connections"
for _ in $(seq 1 30); do
  if docker exec "$PG_NAME" pg_isready -U gymhero -d workout >/dev/null 2>&1; then
    echo "postgres is ready"
    break
  fi
  sleep 2
done
docker exec "$PG_NAME" pg_isready -U gymhero -d workout

# Reach the container directly over the Docker bridge network.
PG_IP="$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$PG_NAME")"
echo "--- Postgres reachable at ${PG_IP}:5432"

export ENV=test
export POSTGRES_HOST="$PG_IP"
export POSTGRES_PORT=5432
export POSTGRES_USER=gymhero
export POSTGRES_PASSWORD=gymhero
export POSTGRES_DB=workout

install_uv
uv sync --frozen --all-groups

uv run alembic upgrade head
uv run alembic downgrade base
uv run alembic upgrade head
