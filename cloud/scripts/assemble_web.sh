#!/bin/sh
set -eu

CLOUD=$(cd "$(dirname "$0")/.." && pwd)
ROOT=$(dirname "$CLOUD")
WEB=${FLUTTER_WEB_BUILD:-$ROOT/app/build/web}
SITE=$ROOT/site
OUT=$CLOUD/public

[ -f "$WEB/index.html" ] && [ -f "$WEB/main.dart.js" ] || {
  echo "No Flutter web build in $WEB: run 'flutter build web --release' in app/ first." >&2
  exit 1
}
grep -q '<base href="/">' "$WEB/index.html" || {
  echo "$WEB/index.html is not built for the root (base href must be /)." >&2
  exit 1
}

grep -q 'useLocalCanvasKit":true' "$WEB/flutter_bootstrap.js" || {
  echo "$WEB loads CanvasKit from Google's CDN: build with --no-web-resources-cdn." >&2
  exit 1
}

for name in $(ls "$WEB"); do
  [ ! -e "$SITE/$name" ] || { echo "Both the app and the site have /$name" >&2; exit 1; }
done

rm -rf "$OUT"
mkdir -p "$OUT"
[ ! -d "$SITE" ] || rsync -a --exclude '/_src/' --exclude '/app-shell/' --exclude '__pycache__/' --exclude '.*' "$SITE/" "$OUT/"
rsync -a --exclude '*.symbols' --exclude '.*' "$WEB/" "$OUT/"

grep -q "__FORMEA_BUILD__" "$OUT/index.html" || {
  echo "$WEB/index.html has no __FORMEA_BUILD__ loader: rebuild the app from the current app/web/index.html." >&2
  exit 1
}
! grep -q 'serviceWorkerVersion: "' "$OUT/flutter_bootstrap.js" || {
  echo "$WEB registers Flutter's own service worker: rebuild with the current app/web/flutter_bootstrap.js." >&2
  exit 1
}
PACKED=$(cd "$OUT" && { echo main.dart.js; ls main.dart.wasm main.dart.mjs 2>/dev/null; find canvaskit assets -type f ! -name '*.png' ! -name '*.jpg' ! -name '*.gz' -size +2k; } | LC_ALL=C sort)
for f in $PACKED; do gzip -9 -n -c "$OUT/$f" > "$OUT/$f.gz"; done
BUILD=$(cd "$OUT" && for f in $PACKED; do shasum -a 256 "$f"; done | shasum -a 256 | cut -c1-16)
LIST=$(printf '%s\n' $PACKED | sed 's|^|"/|; s|$|"|' | paste -sd, -)
size() { [ -f "$OUT/$1.gz" ] && stat -f %z "$OUT/$1.gz" || echo 0; }
if [ -f "$OUT/main.dart.wasm" ]; then
  STARTUP=$(( $(size main.dart.wasm) + $(size main.dart.mjs) + $(size canvaskit/skwasm.wasm) ))
else
  R1=$(size canvaskit/chromium/canvaskit.wasm); R2=$(size canvaskit/canvaskit.wasm)
  STARTUP=$(( $(size main.dart.js) + (R1 > R2 ? R1 : R2) ))
fi
for f in $(cd "$OUT" && find assets -type f \( -name '*.ttf' -o -name '*.otf' -o -name '*Manifest*' -o -name 'purchases_js_hybrid_mappings.js' \) ! -name '*.gz'); do
  STARTUP=$((STARTUP + $(size "$f")))
done
sed -e "s|__FORMEA_BUILD__|$BUILD|" -e "s|__FORMEA_PACKED__|[$LIST]|" -e "s|__FORMEA_STARTUP_BYTES__|$STARTUP|" "$CLOUD/scripts/sw.template.js" > "$OUT/sw.js"
sed -i '' -e "s|__FORMEA_BUILD__|$BUILD|" "$OUT/index.html"
[ ! -e "$SITE/sw.js" ] || { echo "Both the app and the site have /sw.js" >&2; exit 1; }

mkdir -p "$OUT/join"
cp "$OUT/index.html" "$OUT/join/index.html"

echo "Assembled $OUT ($(du -sh "$OUT" | cut -f1), $(find "$OUT" -type f | wc -l | tr -d ' ') files)"
