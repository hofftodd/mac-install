#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/lib/brew.sh"

# Full Xcode from the Mac App Store, via mas (https://github.com/mas-cli/mas).
# Requires being signed in to the App Store app. Large download (10+ GB).
# Afterwards, switches the active developer dir from the Command Line Tools to
# Xcode and accepts the license (both need sudo).
XCODE_APP="/Applications/Xcode.app"
XCODE_MAS_ID=497799835

if [ -d "$XCODE_APP" ]; then
    echo "Xcode already present at $XCODE_APP — skipping App Store install."
else
    ensure_brew_on_path
    command -v mas >/dev/null 2>&1 || brew install mas
    mas install "$XCODE_MAS_ID"
fi

if [ "$(xcode-select -p)" != "$XCODE_APP/Contents/Developer" ]; then
    sudo xcode-select -s "$XCODE_APP/Contents/Developer"
fi
sudo xcodebuild -license accept
sudo xcodebuild -runFirstLaunch

echo "Xcode installed: $(xcodebuild -version | head -1)"
echo "Active developer dir: $(xcode-select -p)"
