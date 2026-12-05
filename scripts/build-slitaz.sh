#!/bin/sh
set -eu
ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
WORK_DIR=${SLITAZ_WORKSPACE:-"$ROOT_DIR/.slitaz-work"}
CHANNEL=${SLITAZ_CHANNEL:-cooking}
METIER_URL=${SLITAZ_METIER_URL:-https://hg.slitaz.org/metier}
FLAVORS_URL=${SLITAZ_FLAVORS_URL:-https://hg.slitaz.org/flavors}
METIER_DIR="$WORK_DIR/src/metier"
FLAVORS_DIR="$WORK_DIR/repos/flavors"
FLAVOR_DIR="$FLAVORS_DIR/zivnz-x86_64"
UPSTREAM_FLAVOR="$FLAVORS_DIR/core-x86_64"
CUSTOM_DIR="$ROOT_DIR/distro/slitaz"
if [ "$(id -u)" -ne 0 ]; then
    echo "Metier needs root to preserve file ownership and setuid bits." >&2
    echo "Run this script with sudo." >&2
    exit 1
fi
command -v hg >/dev/null 2>&1 || { echo "Missing required tool: mercurial (hg)" >&2; exit 1; }
mkdir -p "$WORK_DIR/src" "$WORK_DIR/repos" "$WORK_DIR/x86_64/cache/$CHANNEL" "$ROOT_DIR/dist"
if [ ! -x "$METIER_DIR/metier" ]; then
    rm -rf "$METIER_DIR"
    hg clone "$METIER_URL" "$METIER_DIR"
else
    hg -R "$METIER_DIR" pull -u
fi
# The current upstream Metier revision has one un-commented prose line
# in layers.sh; dash/bash execute it as a command and abort the build.
METIER_LAYERS="$METIER_DIR/lib/layers.sh"
if [ -f "$METIER_LAYERS" ] && grep -Fqx 'one menu entry per layer follow, the biggest first.' "$METIER_LAYERS"; then
    sed -i 's/^one menu entry per layer follow, the biggest first\./# one menu entry per layer follow, the biggest first./' "$METIER_LAYERS"
fi
if [ -f "$METIER_LAYERS" ] && grep -Fqx 'one menu entry per layer follow, the biggest first.' "$METIER_LAYERS"; then
    echo "Failed to patch the malformed upstream Metier comment." >&2
    exit 1
fi
if [ ! -d "$FLAVORS_DIR/.hg" ]; then
    rm -rf "$FLAVORS_DIR"
    hg clone "$FLAVORS_URL" "$FLAVORS_DIR"
else
    hg -R "$FLAVORS_DIR" pull -u
fi
if [ ! -s "$UPSTREAM_FLAVOR/receipt" ] || [ ! -s "$UPSTREAM_FLAVOR/packages.list" ]; then
    echo "The official SliTaz core-x86_64 flavor was not found in $FLAVORS_DIR." >&2
    echo "Check the upstream flavors repository and its current flavor naming." >&2
    exit 1
fi
rm -rf "$FLAVOR_DIR"
mkdir -p "$FLAVOR_DIR"
cp -a "$UPSTREAM_FLAVOR/." "$FLAVOR_DIR/"
cp "$CUSTOM_DIR/receipt" "$FLAVOR_DIR/receipt"
# ZIVNZ Desktop requires a real Openbox session and GTKdialog shell runtime.
for package in openbox gtkdialog; do
    if ! grep -qx "$package" "$FLAVOR_DIR/packages.list"; then
        printf '\n%s\n' "$package" >> "$FLAVOR_DIR/packages.list"
    fi
done
mkdir -p "$FLAVOR_DIR/addfiles"
cp -a "$CUSTOM_DIR/addfiles/." "$FLAVOR_DIR/addfiles/"
cp "$CUSTOM_DIR/distro.sh" "$FLAVOR_DIR/distro.sh"
chmod +x "$FLAVOR_DIR/distro.sh"
# Openbox executes this session hook to launch the ZIVNZ panel at login.
if [ -f "$FLAVOR_DIR/addfiles/etc/xdg/openbox/autostart" ]; then
    chmod +x "$FLAVOR_DIR/addfiles/etc/xdg/openbox/autostart"
fi
export SLITAZ="$WORK_DIR"
bash "$METIER_DIR/metier" version
bash "$METIER_DIR/metier" check zivnz-x86_64
bash "$METIER_DIR/metier" build zivnz-x86_64 --arch x86_64 --channel "$CHANNEL" --compression xz --base "$WORK_DIR" --output "$ROOT_DIR/dist"
echo "ZIVNZ ISO output:"
find "$ROOT_DIR/dist" -maxdepth 1 -type f -name '*.iso' -print
