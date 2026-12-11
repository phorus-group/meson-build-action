#!/bin/bash
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d "$here/work.XXXXXX")"
trap 'rm -rf "$work"' EXIT
fail=0

check() {
  if eval "$2"; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi
}

SOURCE_DIR="$here/fixture" BUILD_DIR="$work/native" "$here/../scripts/build.sh" > /dev/null
check "a native build without cross files" '[ "$("$work/native/native/hello-native")" = "hello " ]'

SOURCE_DIR="$here/fixture" BUILD_DIR="$work/cross" CROSS_FILES="cross-one.txt cross-two.txt" \
  MESON_OPTIONS="-Dgreeting=hi" LLVM_PATH="/opt/llvm-test" LLVM_OPTION=llvm_path INSTALL_DIR="$work/install" \
  "$here/../scripts/build.sh" > /dev/null
check "each cross file gets its own build" '[ -d "$work/cross/cross-one" ] && [ -d "$work/cross/cross-two" ]'
check "both builds install into the install directory" '[ -x "$work/install/bin/hello-one" ] && [ -x "$work/install/bin/hello-two" ]'
check "meson options and the LLVM path reach meson" '[ "$("$work/install/bin/hello-one")" = "hi /opt/llvm-test" ]'

SOURCE_DIR="$here/fixture" BUILD_DIR="$work/no-option" LLVM_PATH="/opt/llvm-test" "$here/../scripts/build.sh" > "$work/no-option.log" 2>&1 || true
check "an LLVM path without the Meson option to pass it stops before meson" 'grep -q "LLVM_OPTION names the Meson option" "$work/no-option.log"'

if SOURCE_DIR="$here/fixture" BUILD_DIR="$work/broken" MESON_OPTIONS="-Dno_such_option=1" \
  "$here/../scripts/build.sh" > /dev/null 2>&1; then
  check "a failing setup fails the script" false
else
  check "a failing setup fails the script" true
fi

exit "$fail"
