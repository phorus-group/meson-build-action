#!/bin/bash
set -euo pipefail

prefix="$1"
tag="$2"
arch="${3:-$(uname -m)}"
work="$(dirname "$prefix")/llvm-src-$tag"

if [ -x "$prefix/bin/llvm-config" ] || [ -f "$prefix/lib/libLLVMCore.a" ]; then
  exit 0
fi
git clone --depth 1 --branch "$tag" https://github.com/llvm/llvm-project.git "$work"
cmake -B "$work/build" -S "$work/llvm" \
  -DCMAKE_INSTALL_PREFIX="$prefix" \
  -DCMAKE_OSX_ARCHITECTURES="$arch" \
  -DLLVM_HOST_TRIPLE="$arch-apple-darwin" \
  -DLLVM_ENABLE_ASSERTIONS=On \
  -DLLVM_ENABLE_ZSTD=Off \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_CXX_FLAGS="-D_LIBCPP_KEEP_TRANSITIVE_INCLUDES_LLVM23" \
  -DLLVM_TARGETS_TO_BUILD="" \
  -DLLVM_BUILD_TOOLS=Off \
  -DLLVM_INCLUDE_BENCHMARKS=Off \
  -DLLVM_VERSION_PRINTER_SHOW_HOST_TARGET_INFO=Off \
  -G Ninja
cmake --build "$work/build"
cmake --install "$work/build"
rm -rf "$work"
