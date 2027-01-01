#!/usr/bin/env bash
# Usage inside a container: COMPILER=gcc|clang BUILD_TYPE=Release|Debug
# The source is read from /src (may be read-only) and logs go to /logs.
set -euo pipefail

SRC=${SRC:-/src}
WORK=${WORK:-/tmp/work}
LOGS=${LOGS:-/logs}
mkdir -p "$LOGS"

group() { echo "::group::$1"; }
endgroup() { echo "::endgroup::"; }
fail() { echo "::error::$1"; exit 1; }

group "Dependencies"
bash "$SRC/.github/scripts/install-deps.sh"
endgroup

case "$COMPILER" in
  gcc) export CC=gcc CXX=g++ ;;
  clang) export CC=clang CXX=clang++ ;;
  *) fail "Unknown COMPILER: $COMPILER" ;;
esac

# CMake writes src/Include/Config.h into the source tree, so work on a copy.
rm -rf "$WORK"
mkdir -p "$WORK"
cp -a "$SRC/." "$WORK"
cd "$WORK"

group "Configure ($COMPILER, $BUILD_TYPE)"
"$CXX" --version
cmake --version
cmake -S . -B build -G Ninja -DCMAKE_EXPORT_COMPILE_COMMANDS=ON 2>&1 | tee "$LOGS/configure.log"
opt=-O3
[ "$BUILD_TYPE" = Debug ] && opt=-O0
grep -q -- " $opt " build/compile_commands.json || fail "$BUILD_TYPE mode was not applied"
endgroup

group "Compile"
# -k 0: keep going after the first error so that every failure is visible.
status=0
cmake --build build -- -k 0 2>&1 | tee "$LOGS/build.log" || status=$?
endgroup
if [ "$status" -ne 0 ]; then
  echo "===== Error summary ====="
  grep -E '(error:|undefined reference|^FAILED:)' "$LOGS/build.log" | head -50 || true
  # Turn errors into GitHub annotations that point to file and line.
  sed -nE "s#^$WORK/([^:]+):([0-9]+):[0-9]+: (fatal )?error: (.*)#::error file=\1,line=\2::\4#p" \
    "$LOGS/build.log" | sort -u | head -20
  fail "Compilation failed"
fi

group "Install"
# No DESTDIR: install(CODE ...) creates the SANE symlinks on the live system.
cmake --install build 2>&1 | tee "$LOGS/install.log"
endgroup

group "Smoke test"
bash "$SRC/.github/scripts/smoke-test.sh" 2>&1 | tee "$LOGS/smoke.log"
endgroup
