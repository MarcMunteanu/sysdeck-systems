#!/usr/bin/env bash
# Downloads the official Alpine 3.25.1 arm64 root filesystem, pinned by digest.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/engine/proot/src/main/assets/alpine-3.25.1-aarch64.rootfs"
SHA=a41bd753a09b7ed72d1914aefb9f61000832301f2027d58baee9489242c1d0cb
mkdir -p "$(dirname "$OUT")"
TMP="$(mktemp "$OUT.XXXXXX")"; trap 'rm -f "$TMP"' EXIT
TOKEN="$(curl -fsSL 'https://auth.docker.io/token?service=registry.docker.io&scope=repository:library/alpine:pull' \
  | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')"
curl -fsSL -H "Authorization: Bearer $TOKEN" \
  "https://registry-1.docker.io/v2/library/alpine/blobs/sha256:$SHA" -o "$TMP"
echo "$SHA  $TMP" | sha256sum -c -
chmod 644 "$TMP"; mv "$TMP" "$OUT"
echo "OK: $OUT"
