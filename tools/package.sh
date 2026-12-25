#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's/^config\/version="\([^"]*\)"/\1/p' project.godot)
name="Stoker-${version:?missing project version}"
folder="build/$name"
mkdir -p "$folder/licenses"
godot --headless --import
godot --headless --script res://tests/smoke.gd
godot --headless --export-release Linux "$folder/Stoker.x86_64"
godot --headless --script res://tools/notices.gd
cp build/Godot-LICENSE.txt assets/fonts/*-OFL.txt "$folder/licenses/"
cp README.md "$folder/"
mkdir -p "$folder/docs"
cp docs/*.png "$folder/docs/"
chmod 755 "$folder/Stoker.x86_64"
tar -C build -czf "build/$name-linux-x86_64.tar.gz" "$name"
printf 'build/%s-linux-x86_64.tar.gz\n' "$name"
