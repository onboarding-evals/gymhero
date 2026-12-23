#!/usr/bin/env bash
# Lint + type check — mirrors the `lint` job in .github/workflows/ci.yaml.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

install_uv
uv sync --frozen --all-groups

uv run ruff format --check
uv run ruff check
uv run mypy
