#!/usr/bin/env bash
# Docker image build — mirrors the `build` job in .github/workflows/ci.yaml.
set -euo pipefail

docker build -t gymhero:ci .
