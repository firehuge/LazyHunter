#!/usr/bin/env bash
# Build the installable WoW Forever zip for LazyHunter.
# Usage: scripts/package.sh <tag-or-version> [output-dir]
# Produces: <out>/LazyHunter-<version>-forever.zip with LazyHunter/ at the zip root.
# Only the LazyHunter/ folder goes into the zip (no README.md, scripts/, .github/, .git).
set -euo pipefail

ADDON="LazyHunter"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${1:-}"
OUT_DIR="${2:-$ROOT/dist}"

if [[ -z "$VERSION" ]]; then
  echo "usage: $0 <tag-or-version> [output-dir]" >&2
  exit 1
fi
VERSION="${VERSION#v}"
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "version must look like 1.2.3 or v1.2.3 (got '$VERSION')" >&2
  exit 1
fi

SRC="$ROOT/$ADDON"
if [[ ! -f "$SRC/$ADDON.toc" ]]; then
  echo "missing $SRC/$ADDON.toc" >&2
  exit 1
fi

TOC_VERSION="$(grep -m1 '^## Version:' "$SRC/$ADDON.toc" | awk '{print $3}' | tr -d '\r')"
if [[ "$TOC_VERSION" != "$VERSION" ]]; then
  echo "warning: $ADDON.toc says Version $TOC_VERSION but packaging $VERSION" >&2
fi

mkdir -p "$OUT_DIR"
OUT_DIR="$(cd "$OUT_DIR" && pwd)"
ZIP="$OUT_DIR/$ADDON-$VERSION-forever.zip"
rm -f "$ZIP"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/$ADDON"
tar -C "$SRC" \
  --exclude='.git' \
  --exclude='*.zip' \
  --exclude='.DS_Store' \
  --exclude='Thumbs.db' \
  -cf - . | tar -C "$STAGE/$ADDON" -xf -

( cd "$STAGE" && zip -r -X -q "$ZIP" "$ADDON" )

listing="$(unzip -Z1 "$ZIP")"
for required in "$ADDON/$ADDON.toc" "$ADDON/Minimap.lua" "$ADDON/Media/minimap.tga"; do
  if ! grep -qx "$required" <<<"$listing"; then
    echo "$ZIP is missing $required" >&2
    exit 1
  fi
done
if grep -qv "^$ADDON/" <<<"$listing"; then
  echo "$ZIP contains entries outside $ADDON/" >&2
  exit 1
fi
if grep -q "^$ADDON/$ADDON/" <<<"$listing"; then
  echo "$ZIP contains a nested $ADDON folder" >&2
  exit 1
fi

echo "built $ZIP"
