#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OS_RELEASE="$ROOT/distro/slitaz/addfiles/etc/os-release"
BUILD="$ROOT/scripts/build-slitaz.sh"
OPENBOX_AUTOSTART="$ROOT/distro/slitaz/addfiles/etc/xdg/openbox/autostart"
SHELL_SCRIPT="$ROOT/distro/slitaz/addfiles/usr/bin/zivnz-shell"
grep -q '^ID=zivnz$' "$OS_RELEASE"
grep -q '^ID_LIKE=slitaz$' "$OS_RELEASE"
grep -q '^VERSION_ID="0.2.0"$' "$OS_RELEASE"
grep -q '^VARIANT_ID=zivnz-desktop$' "$OS_RELEASE"
grep -q 'gtkdialog' "$BUILD"
grep -q 'openbox' "$BUILD"
grep -q 'zivnz-control-center' "$SHELL_SCRIPT"
grep -q 'zivnz-launch' "$SHELL_SCRIPT"
grep -q 'LOCK_DIR=' "$SHELL_SCRIPT"
grep -q 'zivnz-shell' "$OPENBOX_AUTOSTART"
grep -q 'chmod +x.*openbox/autostart' "$BUILD"
echo "ZIVNZ Desktop startup and metadata checks passed."
