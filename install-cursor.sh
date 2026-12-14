#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib/brew.sh"

# Cursor, the AI code editor (https://cursor.com/), now shipped as Grok Build.
# Homebrew renamed its cask from `cursor` to `grok-build-app`, and new installs
# are "Grok Build.app". Earlier installs are still Cursor.app under the old
# `cursor` cask; `brew upgrade` moves those over to the new name itself.
if brew list --cask cursor >/dev/null 2>&1; then
    echo "Cursor is already installed by Homebrew (old cask name; brew upgrade moves it to grok-build-app)."
    exit 0
fi
for dir in /Applications "$HOME/Applications"; do
    if [ -e "$dir/Cursor.app" ] && ! brew list --cask grok-build-app >/dev/null 2>&1; then
        echo "Cursor.app is already installed at $dir/Cursor.app (not by Homebrew) — skipping."
        echo "  It updates itself to Grok Build. To let Homebrew manage it instead,"
        echo "  remove Cursor.app and re-run this script."
        exit 0
    fi
done
cask_install grok-build-app "Grok Build.app"
