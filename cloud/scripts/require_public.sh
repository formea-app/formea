#!/bin/sh
if [ ! -f public/index.html ]; then
  echo "public/ is not assembled: build the Flutter web app and run scripts/assemble_web.sh first (README.md)." >&2
  exit 1
fi
