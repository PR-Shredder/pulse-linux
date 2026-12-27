#!/usr/bin/env bash
# Packs a built Pulse into dist/: a .deb (Debian, Ubuntu, Mint), a .pkg.tar.zst (Arch, CachyOS) and
# an AppImage (any distribution).
#   ./package.sh <pulse-pc folder> [binary]     # after `cargo build --release` in that folder
# Needs dpkg-deb, docker (for Arch's makepkg) and appimagetool.
set -euo pipefail
src=$(realpath "$1")
bin=$(realpath "${2:-$src/target/release/pulse}")
cd "$(dirname "$0")"
v=$(cat VERSION)
rm -rf dist
root=dist/root
install -Dm755 "$bin" $root/usr/bin/pulse
install -Dm644 pulse.desktop $root/usr/share/applications/pulse.desktop
install -Dm644 "$src/crates/pulse-app/icons/pulse.png" $root/usr/share/icons/hicolor/256x256/apps/pulse.png
install -Dm644 "$src/LICENSE" $root/usr/share/licenses/pulse/LICENSE

cp -r $root dist/deb
mkdir dist/deb/DEBIAN
cat > dist/deb/DEBIAN/control <<END
Package: pulse
Version: $v
Architecture: amd64
Maintainer: PR-Shredder <265288993+PR-Shredder@users.noreply.github.com>
Section: sound
Priority: optional
Depends: libc6 (>= 2.35), libgcc-s1, libasound2 | libasound2t64, libfontconfig1, libxkbcommon0, libxkbcommon-x11-0, libx11-6, libx11-xcb1, libxcursor1, libxi6, libegl1, xdg-utils, pkexec | policykit-1
Description: Pulse music player
END
dpkg-deb --root-owner-group --build dist/deb "dist/pulse_${v}_amd64.deb"

mkdir dist/arch
tar -C $root -cf dist/arch/root.tar usr
cat > dist/arch/PKGBUILD <<END
pkgname=pulse
pkgver=$v
pkgrel=1
pkgdesc="Pulse music player"
arch=(x86_64)
url="https://github.com/PR-Shredder/pulse-linux"
license=(MIT)
depends=(glibc gcc-libs alsa-lib fontconfig libxkbcommon libxkbcommon-x11 libx11 libxcursor libxi libglvnd xdg-utils polkit)
options=(!strip !debug)
source=(root.tar)
noextract=(root.tar)
sha256sums=(SKIP)
package() { tar -xf "\$srcdir/root.tar" -C "\$pkgdir"; }
END
docker run --rm -v "$PWD/dist/arch:/pkg" archlinux:base-devel bash -c \
  "useradd builder && chown -R builder /pkg && cd /pkg && su builder -c 'makepkg --nodeps'; s=\$?; chown -R $(id -u):$(id -g) /pkg; exit \$s"
mv dist/arch/*.pkg.tar.zst dist/

cp -r $root dist/Pulse.AppDir
cp pulse.desktop $root/usr/share/icons/hicolor/256x256/apps/pulse.png dist/Pulse.AppDir/
ln -s usr/bin/pulse dist/Pulse.AppDir/AppRun
ARCH=x86_64 appimagetool dist/Pulse.AppDir "dist/Pulse-$v-x86_64.AppImage"
rm -rf dist/root dist/deb dist/arch dist/Pulse.AppDir
ls -l dist
