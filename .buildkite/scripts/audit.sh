#!/usr/bin/env bash
# Dependency vulnerability audit — mirrors the GitHub Actions `audit` job.
# Audits the resolved dependency set for known vulnerabilities.
set -euo pipefail

cd "$(dirname "$0")/../.."
source .buildkite/scripts/lib.sh

install_uv
uv sync --frozen --all-groups

uv run --with pip-audit pip-audit
