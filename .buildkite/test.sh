#!/usr/bin/env bash
# Test suite — mirrors the `test` job in .github/workflows/ci.yaml.
# pytest spins a Postgres testcontainer, so the agent needs a working Docker daemon.
# Coverage is gated at 90% (fail_under in pyproject.toml).
set -euo pipefail
source "$(dirname "$0")/lib.sh"

export ENV=test
export COVERAGE_CORE=ctrace

install_uv
uv sync --frozen --all-groups

uv run pytest --cov=gymhero --cov-report=term-missing tests/
