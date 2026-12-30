#!/bin/sh
set -eu

cd "$(dirname "$0")/.."
out=build/mcpb
rm -rf "$out"
mkdir -p "$out/server"

case "$(uname -s)" in
  Darwin) platform=darwin; program=formea-mcp ;;
  Linux) platform=linux; program=formea-mcp ;;
  *) platform=win32; program=formea-mcp.exe ;;
esac
arch=$(uname -m)

dart compile exe bin/board_mcp.dart -o "$out/server/$program"
chmod 755 "$out/server/$program"
dart run tool/mcpb_manifest.dart > "$out/manifest.json"

version=$(sed -n 's/^version: *//p' pubspec.yaml)
bundle="build/formea-mcp-$version-$platform-$arch.mcpb"
rm -f "$bundle"
(cd "$out" && zip -q -9 -X -r "../$(basename "$bundle")" manifest.json server)

echo "Built $bundle ($(wc -c < "$bundle" | tr -d ' ') bytes), unsigned."
