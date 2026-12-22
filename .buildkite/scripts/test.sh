#!/usr/bin/env bash
# Test suite. Mirrors the `test` job in .github/workflows/ci.yaml.
#
# The suite spins up a Postgres testcontainer (tests/conftest.py uses
# testcontainers.postgres.PostgresContainer), so it needs a working Docker
# daemon — provided by the Buildkite hosted agent.
set -euo pipefail
cd "$(dirname "$0")/../.."
# shellcheck source=.buildkite/scripts/common.sh
source .buildkite/scripts/common.sh

install_uv
uv_sync

# ENV / COVERAGE_CORE match ci.yaml. Ryuk (testcontainers' reaper sidecar) is
# disabled because the hosted agent's namespaced Docker-in-Docker cannot reach
# the reaper's mapped port; the agent is ephemeral so leftover containers are
# discarded with it. This changes only container cleanup, not what is tested.
export ENV=test
export COVERAGE_CORE=ctrace
export TESTCONTAINERS_RYUK_DISABLED=true

echo "+++ :pytest: pytest (with coverage)"
uv run pytest --cov=gymhero --cov-report=xml tests/
