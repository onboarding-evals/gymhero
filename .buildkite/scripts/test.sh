#!/usr/bin/env bash
# Run the test suite — mirrors the GitHub Actions `test` job.
# pytest spins up a Postgres testcontainer, which uses the agent's Docker daemon.
# ENV, COVERAGE_CORE and TESTCONTAINERS_RYUK_DISABLED are set in pipeline.yml.
set -euo pipefail

cd "$(dirname "$0")/../.."
source .buildkite/scripts/lib.sh

install_uv
uv sync --frozen --all-groups

uv run pytest --cov=gymhero --cov-report=xml tests/
