#!/usr/bin/env bash
# Lint + type check. Mirrors the `lint` job in .github/workflows/ci.yaml.
set -euo pipefail
cd "$(dirname "$0")/../.."
# shellcheck source=.buildkite/scripts/common.sh
source .buildkite/scripts/common.sh

install_uv
uv_sync

echo "+++ :python: ruff format --check"
uv run ruff format --check

echo "+++ :python: ruff check"
uv run ruff check

echo "+++ :python: mypy"
uv run mypy
