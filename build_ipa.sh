#!/bin/bash
set -e
ROOT=$PWD
GEN=$ROOT/build/generated/teavm/c
OUT=$ROOT/build/ipa
APP=$OUT/Payload/TeaTest.app
: "${SDK:?set SDK to the path of iPhoneOS10.3.sdk}"
CC="xcrun clang -arch armv7 -isysroot $SDK -miphoneos-version-min=10.0"
rm -rf "$OUT"; mkdir -p "$APP" "$OUT/obj"

n=0
while IFS= read -r src || [ -n "$src" ]; do
  [ -z "$src" ] && continue
  n=$((n+1))
  # TeaVM's main() is renamed so that the iOS app can own the real one
  (cd "$GEN" && $CC -std=gnu11 -O2 -w -Dmain=teavm_main -c "$src" -o "$OUT/obj/$n.o")
done < "$GEN/all.txt"

$CC -fobjc-arc -c ios/main.m -o "$OUT/obj/ios_main.o"
link() { $CC "$OUT"/obj/*.o -framework UIKit -framework Foundation -o "$APP/TeaTest" "$@"; }
# newer Xcode linkers may refuse 32-bit, the classic one is the fallback
link || link -Wl,-ld_classic
lipo -info "$APP/TeaTest"
cp ios/Info.plist "$APP/"
codesign --force --sign - "$APP"
(cd "$OUT" && zip -qr TeaTest.ipa Payload)
echo "OK: build/ipa/TeaTest.ipa"
