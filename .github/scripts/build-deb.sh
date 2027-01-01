#!/usr/bin/env bash
# Build a .deb package in a Debian container, then install and smoke test it.
set -euo pipefail

SRC=${SRC:-/src}
OUT=${OUT:-/out}
WORK=${WORK:-/tmp/deb}

bash "$SRC/.github/scripts/install-deps.sh"
apt-get install -y -q --no-install-recommends dpkg-dev

version=$(awk '/^Version:/{print $2}' "$SRC/epsonscan2.spec")-1
arch=$(dpkg --print-architecture)
multiarch=$(dpkg-architecture -qDEB_HOST_MULTIARCH)
libdir=/usr/lib/$multiarch
stage=$WORK/debian/epsonscan2

rm -rf "$WORK"
mkdir -p "$WORK/source" "$stage/DEBIAN"
cp -a "$SRC/." "$WORK/source"
cd "$WORK/source"

# install(CODE) ignores DESTDIR, so the SANE symlinks are created below.
sed -i '/^install(CODE/d' CMakeLists.txt
cmake -S . -B "$WORK/build" -G Ninja
cmake --build "$WORK/build"
DESTDIR=$stage cmake --install "$WORK/build"

mkdir -p "$stage/usr/lib/udev/rules.d" "$stage$libdir/sane" \
         "$stage/usr/share/applications" "$stage/usr/share/doc/epsonscan2"
mv "$stage/lib/udev/rules.d/60-epsonscan2.rules" "$stage/usr/lib/udev/rules.d/"
rm -rf "${stage:?}/lib" "$stage"/usr/share/doc/epsonscan2-*
for suffix in 1 1.0.0; do
  ln -s ../epsonscan2/libsane-epsonscan2.so "$stage$libdir/sane/libsane-epsonscan2.so.$suffix"
done
sed "s|^Icon=.*|Icon=$libdir/epsonscan2/Resources/Icons/escan2_app.png|" \
  desktop/deb/x86_64/epsonscan2.desktop > "$stage/usr/share/applications/epsonscan2.desktop"
install -m644 AUTHORS NEWS README "$stage/usr/share/doc/epsonscan2/"
install -m644 COPYING "$stage/usr/share/doc/epsonscan2/copyright"

# dpkg-shlibdeps needs a minimal debian/control to work out the dependencies.
cd "$WORK"
printf 'Source: epsonscan2\n\nPackage: epsonscan2\nArchitecture: any\n' > debian/control
depends=$(dpkg-shlibdeps -O -l"$stage$libdir/epsonscan2" \
  "$stage/usr/bin/epsonscan2" "$stage$libdir"/epsonscan2/detectalert \
  "$stage$libdir"/epsonscan2/*.so | sed -n 's/^shlibs:Depends=//p')

cat > "$stage/DEBIAN/control" <<EOF
Package: epsonscan2
Version: $version
Architecture: $arch
Maintainer: epsonscan2 CI <noreply@localhost>
Depends: $depends, libsane1
Section: graphics
Priority: optional
Description: Epson Scan 2 scanner utility
 Scanner application and SANE backend for Epson scanners.
EOF
echo /etc/sane.d/dll.d/epsonscan2 > "$stage/DEBIAN/conffiles"
printf '#!/bin/sh\nudevadm control --reload-rules >/dev/null 2>&1 || true\n' > "$stage/DEBIAN/postinst"
chmod 755 "$stage/DEBIAN/postinst"

deb=$OUT/epsonscan2_${version}_$arch.deb
dpkg-deb --root-owner-group --build "$stage" "$deb"
dpkg-deb --info "$deb"
apt-get install -y "$deb"
bash "$SRC/.github/scripts/smoke-test.sh"
