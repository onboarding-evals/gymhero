#!/usr/bin/env bash
# Dependency vulnerability audit. Mirrors the `audit` job in .github/workflows/ci.yaml.
set -euo pipefail
cd "$(dirname "$0")/../.."
# shellcheck source=.buildkite/scripts/common.sh
source .buildkite/scripts/common.sh

install_uv
uv_sync

echo "+++ :lock: pip-audit"
# Audit the resolved dependency set for known vulnerabilities.
uv run --with pip-audit pip-audit
