#!/bin/bash
# Build script for the Swift Adapter

DIR="$(cd "$(dirname "$0")" && pwd)"
PACKAGE_DIR="$DIR/kosher-swift-adapter"

echo "Building Swift Adapter..."
cd "$PACKAGE_DIR" && swift build -c debug
