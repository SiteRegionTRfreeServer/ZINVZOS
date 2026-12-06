#!/bin/sh
set -eu
ROOTFS=${ROOTFS:-"${1:?Usage: distro.sh WORKDIR}/rootfs"}
mkdir -p "$ROOTFS/etc" "$ROOTFS/usr/share" "$ROOTFS/usr/lib" \
    "$ROOTFS/usr/bin" "$ROOTFS/etc/slitaz" \
    "$ROOTFS/etc/skel/.config/slitaz" \
    "$ROOTFS/etc/skel/.config/openbox"
cat > "$ROOTFS/etc/zivnz-release" <<'EOF'
ZIVNZ OS 0.3.0
Base: SliTaz GNU/Linux 5.1 x86_64
Desktop: ZIVNZ Openbox Desktop
EOF
if [ -s "$ROOTFS/etc/os-release" ]; then
    cp "$ROOTFS/etc/os-release" "$ROOTFS/usr/lib/os-release"
fi
if [ ! -f "$ROOTFS/etc/issue" ]; then
    printf 'ZIVNZ OS 0.3.0\n' > "$ROOTFS/etc/issue"
fi

# Set the window manager and real default applications for SliTaz wrappers.
cat > "$ROOTFS/etc/slitaz/applications.conf" <<'EOF'
FILE_MANAGER="pcmanfm"
BROWSER="firefox"
EDITOR="l3afpad"
TERMINAL="lxterminal"
WINDOW_MANAGER="openbox-session"
EOF
cp "$ROOTFS/etc/slitaz/applications.conf" \
    "$ROOTFS/etc/skel/.config/slitaz/applications.conf"

# SLiM starts one global session entry point; no per-user .xinitrc required.
cat > "$ROOTFS/usr/bin/zivnz-session" <<'EOF'
#!/bin/sh
exec /usr/bin/openbox-session
EOF
chmod 0755 "$ROOTFS/usr/bin/zivnz-session"

# Passwordless live login as tux; keep the classic SLiM display manager.
if [ -f "$ROOTFS/etc/slim.conf" ]; then
    for setting in default_user auto_login login_cmd; do
        case "$setting" in
            default_user) value='default_user tux' ;;
            auto_login) value='auto_login yes' ;;
            login_cmd) value='login_cmd exec /bin/sh -l /usr/bin/zivnz-session' ;;
        esac
        if grep -Eq "^[[:space:]#]*${setting}[[:space:]]" "$ROOTFS/etc/slim.conf"; then
            sed -i "s|^[[:space:]#]*${setting}[[:space:]].*|${value}|" "$ROOTFS/etc/slim.conf"
        else
            printf '%s\n' "$value" >> "$ROOTFS/etc/slim.conf"
        fi
    done
else
    echo "SLiM configuration missing from the built rootfs." >&2
    exit 1
fi

if [ -f "$ROOTFS/etc/rcS.conf" ]; then
    if grep -q '^LOGIN_MANAGER=' "$ROOTFS/etc/rcS.conf"; then
        sed -i 's/^LOGIN_MANAGER=.*/LOGIN_MANAGER="slim"/' "$ROOTFS/etc/rcS.conf"
    else
        printf '\nLOGIN_MANAGER="slim"\n' >> "$ROOTFS/etc/rcS.conf"
    fi
fi

# Start the classic Openbox desktop components after X is ready.
# pidof guards against duplicate execution by system and user autostart hooks.
cat > "$ROOTFS/etc/skel/.config/openbox/autostart.sh" <<'EOF'
#!/bin/sh
if ! pidof pcmanfm >/dev/null 2>&1; then
    (sleep 1; pcmanfm --desktop) &
fi
if ! pidof lxpanel >/dev/null 2>&1; then
    (sleep 2; lxpanel) &
fi
(sleep 3; zivnz-shell >/tmp/zivnz-shell.log 2>&1) &
EOF
chmod 0755 "$ROOTFS/etc/skel/.config/openbox/autostart.sh"
