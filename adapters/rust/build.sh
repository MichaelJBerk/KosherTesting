#!/bin/bash
DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DIR/kosher-rust-adapter" && cargo build --release
