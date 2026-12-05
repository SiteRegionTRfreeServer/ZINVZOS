#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OS_RELEASE="$ROOT/distro/slitaz/addfiles/etc/os-release"
grep -q '^ID=zivnz$' "$OS_RELEASE"
grep -q '^ID_LIKE=slitaz$' "$OS_RELEASE"
grep -q '^VERSION_ID="0.2.0"$' "$OS_RELEASE"
grep -q '^VARIANT_ID=zivnz-desktop$' "$OS_RELEASE"
grep -q 'gtkdialog' "$ROOT/scripts/build-slitaz.sh"
grep -q 'zivnz-control-center' "$ROOT/distro/slitaz/addfiles/usr/bin/zivnz-shell"
grep -q 'zivnz-launch' "$ROOT/distro/slitaz/addfiles/usr/bin/zivnz-shell"
grep -q 'Exec=zivnz-shell' "$ROOT/distro/slitaz/addfiles/etc/xdg/autostart/zivnz-shell.desktop"
echo "ZIVNZ Desktop static checks passed."
