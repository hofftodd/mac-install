#!/usr/bin/env bash
set -euo pipefail

# Metal toolchain (metal/metallib GPU shader compiler). Needed to build native
# Metal kernels, e.g. oMLX's --with-custom-kernel. Requires full Xcode
# (install-xcode.sh); Xcode 26+ ships it as a separately downloaded component.
XCODE_APP="/Applications/Xcode.app"

if [ ! -d "$XCODE_APP" ]; then
    echo "Xcode not found at $XCODE_APP — run install-xcode.sh first." >&2
    exit 1
fi

if [ "$(xcode-select -p)" != "$XCODE_APP/Contents/Developer" ]; then
    sudo xcode-select -s "$XCODE_APP/Contents/Developer"
fi

if xcrun metal --version >/dev/null 2>&1; then
    echo "Metal toolchain already available — skipping download."
else
    xcodebuild -downloadComponent MetalToolchain
fi

echo "Metal toolchain installed: $(xcrun -f metal)"
