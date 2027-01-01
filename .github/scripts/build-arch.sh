#!/usr/bin/env bash
# Build packaging/arch/PKGBUILD in an Arch container, then install and smoke test it.
set -euo pipefail

SRC=${SRC:-/src}
OUT=${OUT:-/out}

bash "$SRC/.github/scripts/install-deps.sh"

work=$(mktemp -d)
cp "$SRC/packaging/arch/PKGBUILD" "$work/"
name=$(sed -n 's/^pkgname=//p' "$work/PKGBUILD")
version=$(sed -n 's/^pkgver=//p' "$work/PKGBUILD")
tar -C "$SRC" --exclude=.git --exclude=ci-out \
    --transform "flags=r;s,^\./,$name-$version/," \
    -czf "$work/$name-$version.tar.gz" .

# makepkg refuses to run as root.
useradd -m builder
chown -R builder "$work"
su builder -c "cd '$work' && makepkg --noconfirm" 2>&1 | tee "$OUT/makepkg.log"
cp "$work"/*.pkg.tar.zst "$OUT/"

pacman -U --noconfirm "$work"/*.pkg.tar.zst
bash "$SRC/.github/scripts/smoke-test.sh"
