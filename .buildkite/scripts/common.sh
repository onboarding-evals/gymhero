#!/usr/bin/env bash
# Shared helpers for the Buildkite CI scripts.
#
# Sourced (not executed) by the per-step scripts so that the PATH changes and
# installed tooling are visible to the rest of the step. Mirrors the toolchain
# the project's GitHub Actions workflow (.github/workflows/ci.yaml) pins:
# astral-sh/setup-uv @ 0.12.3, which in turn provides the project's Python 3.13.
set -euo pipefail

# Keep this in lockstep with .github/workflows/ci.yaml and mise.toml.
UV_VERSION="0.12.3"

# Pin the interpreter to match the GitHub Actions workflow (setup-uv
# python-version: 3.13) and mise.toml (python = "3.13"). Without this, uv would
# resolve the newest Python satisfying requires-python (>=3.13), diverging from
# the version the project's own CI runs on. uv downloads it if absent.
export UV_PYTHON="3.13"

install_uv() {
  if command -v uv >/dev/null 2>&1 && [ "$(uv --version | awk '{print $2}')" = "${UV_VERSION}" ]; then
    echo "--- :package: uv ${UV_VERSION} already present"
  else
    echo "--- :package: Installing uv ${UV_VERSION}"
    # Pinned installer; UV_INSTALL_DIR lands uv on the default PATH.
    curl -LsSf "https://astral.sh/uv/${UV_VERSION}/install.sh" \
      | env UV_INSTALL_DIR=/usr/local/bin INSTALLER_NO_MODIFY_PATH=1 sh
  fi
  uv --version
}

uv_sync() {
  # --frozen: fail rather than silently resolve if uv.lock is out of date.
  # --all-groups: dev (ruff, mypy) + test (pytest, testcontainers), as in CI.
  echo "--- :package: uv sync --frozen --all-groups"
  uv sync --frozen --all-groups
}
