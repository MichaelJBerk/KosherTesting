#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
# Dynamically find the binary path
BINARY=$(find "$DIR/kosher-swift-adapter/.build" -name kosher-swift-adapter -type f | grep -v ".dSYM" | head -n 1)

if [ -z "$BINARY" ]; then
    echo "Error: Binary not found. Please build first." >&2
    exit 1
fi

TZ="$4" "$BINARY" "$@"
