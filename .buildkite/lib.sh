#!/usr/bin/env bash
# Shared helpers for Buildkite CI steps.

# Install the exact uv version this project pins (mise.toml / GitHub CI use 0.12.3).
# uv itself provisions the Python 3.13 interpreter required by pyproject.toml.
install_uv() {
  curl -LsSf https://astral.sh/uv/0.12.3/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
  uv --version
}
