#!/bin/sh
set -eu
ROOTFS=${ROOTFS:-"$1/rootfs"}
mkdir -p "$ROOTFS/etc" "$ROOTFS/usr/share"
cat > "$ROOTFS/etc/zivnz-release" <<'EOF'
ZIVNZ OS 0.1.0
Base: SliTaz GNU/Linux 5.1 x86_64
Desktop: Cocon
EOF
if [ ! -f "$ROOTFS/etc/issue" ]; then
    printf 'ZIVNZ OS 0.1.0\\n' > "$ROOTFS/etc/issue"
fi
