#!/usr/bin/env bash

set -e

name="mksls"

echo "Compiling..."
cargo build --release 2>/dev/null || (echo "Compilation failed :(" && exit 1)

cd "$(dirname "$0")"
src="$(pwd)/target/release/$name"
dst="$HOME/.local/bin/$name"
cp "$src" "$dst" || (echo "Failed to copy $name to $dst :(" && exit 1)

echo "$name successfully installed! ($dst)"
