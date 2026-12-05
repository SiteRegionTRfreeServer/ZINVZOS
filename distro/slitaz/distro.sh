#!/bin/sh
set -eu
ROOTFS=${ROOTFS:-"$1/rootfs"}
mkdir -p "$ROOTFS/etc" "$ROOTFS/usr/share" "$ROOTFS/usr/lib"
cat > "$ROOTFS/etc/zivnz-release" <<'EOF'
ZIVNZ OS 0.2.0
Base: SliTaz GNU/Linux 5.1 x86_64
Desktop: ZIVNZ Desktop (initial shell) on Openbox
EOF
if [ -s "$ROOTFS/etc/os-release" ]; then
    cp "$ROOTFS/etc/os-release" "$ROOTFS/usr/lib/os-release"
fi
if [ ! -f "$ROOTFS/etc/issue" ]; then
    printf 'ZIVNZ OS 0.2.0\n' > "$ROOTFS/etc/issue"
fi
