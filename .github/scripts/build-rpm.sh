#!/usr/bin/env bash
# Build the RPM from epsonscan2.spec in a Fedora container, then install it.
set -euo pipefail

SRC=${SRC:-/src}
OUT=${OUT:-/out}

dnf install -y rpm-build 'dnf-command(builddep)' tar gzip

name=$(awk '/^Name:/{print $2}' "$SRC/epsonscan2.spec")
version=$(awk '/^Version:/{print $2}' "$SRC/epsonscan2.spec")
top=$(mktemp -d)
mkdir -p "$top/SOURCES"

# Archive and folder names follow Source0 and %autosetup in the spec.
tar -C "$SRC" --exclude=.git --exclude=.github --exclude=ci-out \
    --transform "s,^\.,$name-$version-1," \
    -czf "$top/SOURCES/$name-$version-1.src.tar.gz" .

dnf builddep -y "$SRC/epsonscan2.spec"
rpmbuild -ba --define "_topdir $top" "$SRC/epsonscan2.spec" 2>&1 | tee "$OUT/rpmbuild.log" || {
  grep -E 'error:|^RPM build errors' -A3 "$OUT/rpmbuild.log" | head -40
  echo "::error::rpmbuild failed"
  exit 1
}
find "$top/RPMS" "$top/SRPMS" -name '*.rpm' -exec cp {} "$OUT/" \;

dnf install -y sane-backends "$top"/RPMS/*/"$name-$version"-*.rpm
bash "$SRC/.github/scripts/smoke-test.sh"
