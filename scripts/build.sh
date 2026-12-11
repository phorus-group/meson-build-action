#!/bin/bash
set -euo pipefail

source_dir="$(cd "${SOURCE_DIR:-.}" && pwd)"
build_root="${BUILD_DIR:-build}"
mkdir -p "$build_root"
build_root="$(cd "$build_root" && pwd)"

read -r -a cross_files <<< "${CROSS_FILES:-}"
read -r -a meson_options <<< "${MESON_OPTIONS:-}"
if [ -n "${LLVM_PATH:-}" ]; then
  meson_options+=("-D${LLVM_OPTION:?LLVM_OPTION names the Meson option for the LLVM path}=$LLVM_PATH")
fi
if [ -n "${NATIVE_FILE:-}" ]; then
  meson_options+=("--native-file" "$source_dir/$NATIVE_FILE")
fi
if [ -n "${INSTALL_DIR:-}" ]; then
  mkdir -p "$INSTALL_DIR"
  meson_options+=("--prefix" "$(cd "$INSTALL_DIR" && pwd)")
fi

build() {
  local dir="$1"
  shift
  meson setup "$dir" "$source_dir" --buildtype "${BUILD_TYPE:-release}" \
    ${meson_options[@]+"${meson_options[@]}"} "$@"
  meson compile -C "$dir"
  if [ -n "${INSTALL_DIR:-}" ]; then
    meson install -C "$dir"
  fi
}

if [ "${#cross_files[@]}" -eq 0 ]; then
  build "$build_root/native"
else
  for file in "${cross_files[@]}"; do
    name="$(basename "$file")"
    build "$build_root/${name%.*}" --cross-file "$source_dir/$file"
  done
fi
