#!/usr/bin/env bash
# Migrations round-trip. Mirrors the `migrations` job in .github/workflows/ci.yaml.
#
# GitHub Actions attaches a `postgres:16-alpine` service container; here we run
# the same image ourselves on the hosted agent's Docker daemon and point Alembic
# at it via the POSTGRES_* env vars (alembic.ini / migrations/env.py read these).
# Exercises the sync driver (psycopg2) and proves migrations are reversible.
set -euo pipefail
cd "$(dirname "$0")/../.."
# shellcheck source=.buildkite/scripts/common.sh
source .buildkite/scripts/common.sh

PG_CONTAINER="gymhero-ci-pg-${BUILDKITE_BUILD_NUMBER:-local}"

cleanup() {
  docker rm -f "${PG_CONTAINER}" >/dev/null 2>&1 || true
}
trap cleanup EXIT

export ENV=test
export POSTGRES_HOST=localhost
export POSTGRES_PORT=5432
export POSTGRES_USER=gymhero
export POSTGRES_PASSWORD=gymhero
export POSTGRES_DB=workout

echo "--- :postgres: starting postgres:16-alpine"
docker run -d --name "${PG_CONTAINER}" \
  -e POSTGRES_USER="${POSTGRES_USER}" \
  -e POSTGRES_PASSWORD="${POSTGRES_PASSWORD}" \
  -e POSTGRES_DB="${POSTGRES_DB}" \
  -p "${POSTGRES_PORT}:5432" \
  postgres:16-alpine

echo "--- :postgres: waiting for readiness"
for i in $(seq 1 30); do
  if docker exec "${PG_CONTAINER}" pg_isready -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" >/dev/null 2>&1; then
    echo "postgres ready after ${i}s"
    break
  fi
  if [ "${i}" -eq 30 ]; then
    echo "postgres did not become ready in time" >&2
    docker logs "${PG_CONTAINER}" >&2 || true
    exit 1
  fi
  sleep 1
done

install_uv
uv_sync

echo "+++ :alembic: upgrade head"
uv run alembic upgrade head

echo "+++ :alembic: downgrade base"
uv run alembic downgrade base

echo "+++ :alembic: upgrade head"
uv run alembic upgrade head
