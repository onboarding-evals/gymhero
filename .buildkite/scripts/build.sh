#!/usr/bin/env bash
# Docker image build. Mirrors the `build` job in .github/workflows/ci.yaml.
set -euo pipefail
cd "$(dirname "$0")/../.."

echo "+++ :docker: docker build"
docker build -t gymhero:ci .
