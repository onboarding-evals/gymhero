#!/usr/bin/env bash
# Dependency vulnerability audit — mirrors the `audit` job in
# .github/workflows/ci.yaml. Audits the resolved dependency set with pip-audit.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

install_uv
uv sync --frozen --all-groups

uv run --with pip-audit pip-audit
