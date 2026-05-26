#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
BINARY="$DIR/kosher-rust-adapter/target/release/kosher-rust-adapter"

if [ ! -f "$BINARY" ]; then
    echo "Building Rust adapter..." >&2
    "$DIR/build.sh" >&2
fi

"$BINARY" "$@"
