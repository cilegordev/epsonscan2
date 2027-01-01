#!/usr/bin/env bash
# Check an ALREADY installed epsonscan2. No scanner is needed.
set -euo pipefail

fail() { echo "::error::Smoke test: $1"; exit 1; }

libdir=$(dirname "$(find /usr/lib /usr/lib64 -name libsane-epsonscan2.so -path '*/epsonscan2/*' 2>/dev/null | head -1)")
[ -d "$libdir" ] && [ "$libdir" != . ] || fail "libsane-epsonscan2.so is not installed"
sanedir="$(dirname "$libdir")/sane"

echo "== Installed files"
for f in /usr/bin/epsonscan2 "$libdir/detectalert" "$libdir/Resources" \
         "$libdir/libcommonutility.so" "$libdir/libepsonscan2.so" \
         "$libdir/libes2command.so" "$libdir/libes2fileformat.so" \
         "$libdir/libepsonscansdk.so" "$sanedir/libsane-epsonscan2.so.1" \
         /etc/sane.d/dll.d/epsonscan2; do
  [ -e "$f" ] || fail "$f is missing"
done

echo "== All libraries and symbols resolve"
for f in /usr/bin/epsonscan2 "$libdir/detectalert" "$libdir"/*.so; do
  out=$(LD_LIBRARY_PATH="$libdir" ldd -r "$f" 2>&1)
  if grep -E 'not found|undefined symbol' <<<"$out"; then
    fail "unresolved dependencies in $f"
  fi
done

export QT_QPA_PLATFORM=offscreen HOME=/tmp/smoke-home
rm -rf "$HOME" && mkdir -p "$HOME"

echo "== Command line mode"
out=$(timeout 30 epsonscan2 --help) || fail "epsonscan2 --help failed"
grep -q -- '--list' <<<"$out" || fail "unexpected help text"

echo "== GUI starts"
status=0
timeout 10 epsonscan2 || status=$?
# 124 means it was still running when timeout stopped it.
[ "$status" -eq 124 ] || fail "GUI exited on its own (status $status)"

echo "== SANE loads the backend"
out=$(SANE_DEBUG_DLL=4 timeout 60 scanimage -L 2>&1) || true
grep -q 'epsonscan2' <<<"$out" || fail "backend is not registered in SANE"
if grep -E 'dlopen\(\) failed.*epsonscan2|couldn.t find.*epsonscan2' <<<"$out"; then
  fail "SANE failed to load the backend"
fi
grep -E 'epsonscan2' <<<"$out" | head -8

echo "Smoke test passed"
