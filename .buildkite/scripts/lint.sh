#!/usr/bin/env bash
# Lint, format-check and type-check — mirrors the GitHub Actions `lint` job.
set -euo pipefail

cd "$(dirname "$0")/../.."
source .buildkite/scripts/lib.sh

install_uv
uv sync --frozen --all-groups

uv run ruff format --check
uv run ruff check
uv run mypy
