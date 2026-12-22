#!/usr/bin/env bash
# Shared helpers for Buildkite CI steps.

# Install uv, pinned to $UV_VERSION, and put it on PATH. uv is not preinstalled
# on the hosted agents. uv then manages the project's Python 3.13 toolchain.
install_uv() {
  curl -LsSf "https://astral.sh/uv/${UV_VERSION}/install.sh" | sh
  export PATH="${HOME}/.local/bin:${PATH}"
  uv --version
}
