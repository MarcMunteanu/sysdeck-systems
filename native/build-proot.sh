#!/usr/bin/env bash
# Builds PRoot (GPL-2.0-or-later) and its loader for arm64 Android.
# Usage: ANDROID_NDK=/path/to/ndk native/build-proot.sh
set -euo pipefail
: "${ANDROID_NDK:?set ANDROID_NDK to an NDK r28+ directory}"
awk 'BEGIN { exit strtonum("0x10") != 16 }' 2>/dev/null ||
  { echo "awk must be GNU awk (install gawk)" >&2; exit 1; }
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$ROOT/native/.work"
OUT="$ROOT/engine/proot/src/main/jniLibs/arm64-v8a"
PROOT_COMMIT=99b8563e8ed3aa05470578ad1336c4e0c2a1be87
TALLOC_URL=https://raw.githubusercontent.com/samba-team/samba/talloc-2.4.2/lib/talloc
TC="$(echo "$ANDROID_NDK"/toolchains/llvm/prebuilt/*/bin)"
CC="$TC/aarch64-linux-android28-clang"

TALLOC="$WORK/talloc"; PROOT="$WORK/proot"
mkdir -p "$TALLOC" "$OUT"

curl -fsSL "$TALLOC_URL/talloc.c" -o "$TALLOC/talloc.c"
curl -fsSL "$TALLOC_URL/talloc.h" -o "$TALLOC/talloc.h"
(cd "$TALLOC" && sha256sum -c - <<'SUMS'
0aada1ff3901ea01f3e0f74058ef87a5966f7999cd64f9a572dd77f6e20b51fc  talloc.c
e01fb092aaed2b431be26674e2b791c77fb5984537c29b514e957582c6b31465  talloc.h
SUMS
)
cp "$ROOT/native/talloc-shim/replace.h" "$TALLOC/"
"$CC" -O2 -fPIC -I"$TALLOC" -c "$TALLOC/talloc.c" -o "$TALLOC/talloc.o"
rm -f "$TALLOC/libtalloc.a"
"$TC/llvm-ar" rcs "$TALLOC/libtalloc.a" "$TALLOC/talloc.o"

[ -d "$PROOT/.git" ] || git init -q "$PROOT"
git -C "$PROOT" fetch -q --depth 1 https://github.com/termux/proot "$PROOT_COMMIT"
git -C "$PROOT" checkout -qf "$PROOT_COMMIT"
git -C "$PROOT" clean -fdxq

make -C "$PROOT/src" -j"$(nproc)" CC="$CC" LD="$CC" STRIP="$TC/llvm-strip" \
  OBJCOPY="$TC/llvm-objcopy" OBJDUMP="$TC/llvm-objdump" \
  PROOT_UNBUNDLE_LOADER=/nonexistent \
  CFLAGS="-O2 -I$TALLOC -DARG_MAX=131072 -DPROOT_UNBUNDLE_LOADER='\"/nonexistent\"'" \
  LDFLAGS="-L$TALLOC -ltalloc -Wl,-z,noexecstack -Wl,-z,max-page-size=16384" \
  proot
install -m755 "$PROOT/src/proot" "$OUT/libproot.so"
install -m755 "$PROOT/src/loader/loader" "$OUT/libproot-loader.so"
"$TC/llvm-strip" "$OUT/libproot.so"
echo "OK: $OUT"
