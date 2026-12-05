#!/bin/sh
set -eu
ROOTFS=${ROOTFS:-"${1:?Usage: distro.sh WORKDIR}/rootfs"}
mkdir -p "$ROOTFS/etc" "$ROOTFS/usr/share" "$ROOTFS/usr/lib" \
    "$ROOTFS/etc/slitaz" "$ROOTFS/etc/skel/.config/slitaz" \
    "$ROOTFS/etc/skel/.config/openbox"
cat > "$ROOTFS/etc/zivnz-release" <<'EOF'
ZIVNZ OS 0.2.0
Base: SliTaz GNU/Linux 5.1 x86_64
Desktop: ZIVNZ Desktop on standalone Openbox
EOF
if [ -s "$ROOTFS/etc/os-release" ]; then
    cp "$ROOTFS/etc/os-release" "$ROOTFS/usr/lib/os-release"
fi
if [ ! -f "$ROOTFS/etc/issue" ]; then
    printf 'ZIVNZ OS 0.2.0\\n' > "$ROOTFS/etc/issue"
fi

# SliTaz selects the graphical session through applications.conf.
# Set both the system default and the live user's skeleton default.
printf 'WINDOW_MANAGER="openbox-session"\\n' > "$ROOTFS/etc/slitaz/applications.conf"
cp "$ROOTFS/etc/slitaz/applications.conf" \
    "$ROOTFS/etc/skel/.config/slitaz/applications.conf"

# Cocon's display manager is not part of this flavor; use the classic SLiM.
if [ -f "$ROOTFS/etc/rcS.conf" ]; then
    if grep -q '^LOGIN_MANAGER=' "$ROOTFS/etc/rcS.conf"; then
        sed -i 's/^LOGIN_MANAGER=.*/LOGIN_MANAGER="slim"/' "$ROOTFS/etc/rcS.conf"
    else
        printf '\\nLOGIN_MANAGER="slim"\\n' >> "$ROOTFS/etc/rcS.conf"
    fi
fi

# Openbox's native autostart hook starts the ZIVNZ panel after the WM.
cat > "$ROOTFS/etc/skel/.config/openbox/autostart.sh" <<'EOF'
#!/bin/sh
(sleep 2; zivnz-shell >/tmp/zivnz-shell.log 2>&1) &
EOF
chmod +x "$ROOTFS/etc/skel/.config/openbox/autostart.sh"
