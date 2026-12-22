#!/usr/bin/env bash
# Alembic migration round-trip — mirrors the GitHub Actions `migrations` job.
# Exercises the sync driver (psycopg2) and proves migrations are reversible by
# upgrading to head, downgrading to base, then upgrading to head again.
#
# GitHub Actions uses a `services:` Postgres; here we start an equivalent
# Postgres container ourselves and connect to it over the published port.
set -euo pipefail

cd "$(dirname "$0")/../.."
source .buildkite/scripts/lib.sh

PG_CONTAINER="gymhero-migrations-pg"
cleanup() { docker rm -f "$PG_CONTAINER" >/dev/null 2>&1 || true; }
trap cleanup EXIT

export POSTGRES_USER=gymhero
export POSTGRES_PASSWORD=gymhero
export POSTGRES_DB=workout
export POSTGRES_PORT=5432
export POSTGRES_HOST=localhost
export ENV=test

docker run -d --name "$PG_CONTAINER" \
  -e POSTGRES_USER="$POSTGRES_USER" \
  -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
  -e POSTGRES_DB="$POSTGRES_DB" \
  -p "${POSTGRES_PORT}:5432" \
  postgres:16-alpine

# Wait for Postgres to accept connections.
for _ in $(seq 1 30); do
  if docker exec "$PG_CONTAINER" pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done
docker exec "$PG_CONTAINER" pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"

install_uv
uv sync --frozen --all-groups

uv run alembic upgrade head
uv run alembic downgrade base
uv run alembic upgrade head
