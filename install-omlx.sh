#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib/brew.sh"

# oMLX, LLM inference server for Apple Silicon (continuous batching, tiered KV
# cache, OpenAI-compatible API). See https://github.com/jundot/omlx
# Requires Apple Silicon and macOS 15+. Native custom Metal kernels need full
# Xcode; they're enabled automatically when the Metal compiler is available.
if [ "$(uname -m)" != "arm64" ]; then
    echo "oMLX requires Apple Silicon — skipping." >&2
    exit 1
fi

ensure_brew_on_path
brew tap jundot/omlx https://github.com/jundot/omlx

# Upgrade outdated dependencies up front. Otherwise brew upgrades them during
# the omlx install and trips over its own keg lock ("has already locked
# /opt/homebrew/Cellar/openssl@3").
outdated_deps=$(comm -12 \
    <(brew deps --formula jundot/omlx/omlx | sort) \
    <(brew outdated --formula --quiet | sort))
if [ -n "$outdated_deps" ]; then
    echo "Upgrading outdated oMLX dependencies: $(echo $outdated_deps)"
    # shellcheck disable=SC2086
    brew upgrade $outdated_deps
fi

if xcrun metal --version >/dev/null 2>&1; then
    brew install jundot/omlx/omlx --with-custom-kernel
else
    echo "Metal toolchain not found (see install-metal-toolchain.sh) — installing without custom kernels."
    brew install jundot/omlx/omlx
fi

echo "oMLX installed."
echo "Start the background server: brew services start omlx (or: omlx start)"
echo "API: http://localhost:8000/v1   Admin/chat UI: http://localhost:8000/admin"
