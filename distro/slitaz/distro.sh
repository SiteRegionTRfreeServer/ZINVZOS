#!/bin/sh
set -eu
ROOTFS=${ROOTFS:-"${1:?Usage: distro.sh WORKDIR}/rootfs"}
mkdir -p "$ROOTFS/etc" "$ROOTFS/usr/share" "$ROOTFS/usr/lib" \
    "$ROOTFS/usr/bin" "$ROOTFS/etc/slitaz" \
    "$ROOTFS/etc/skel/.config/slitaz" \
    "$ROOTFS/etc/skel/.config/openbox" \
    "$ROOTFS/etc/skel/.config/gtk-3.0" \
    "$ROOTFS/etc/skel/.config/pcmanfm/LXDE"
cat > "$ROOTFS/etc/zivnz-release" <<'EOF'
ZIVNZ OS 0.3.0
Base: SliTaz GNU/Linux 5.1 x86_64
Desktop: Jungla Aqua Desktop
EOF
if [ -s "$ROOTFS/etc/os-release" ]; then
    cp "$ROOTFS/etc/os-release" "$ROOTFS/usr/lib/os-release"
fi
if [ ! -f "$ROOTFS/etc/issue" ]; then
    printf 'ZIVNZ OS 0.3.0\n' > "$ROOTFS/etc/issue"
fi
cat > "$ROOTFS/etc/slitaz/applications.conf" <<'EOF'
FILE_MANAGER="pcmanfm"
BROWSER="firefox"
EDITOR="l3afpad"
TERMINAL="lxterminal"
WINDOW_MANAGER="openbox-session"
EOF
cp "$ROOTFS/etc/slitaz/applications.conf" "$ROOTFS/etc/skel/.config/slitaz/applications.conf"
cat > "$ROOTFS/etc/skel/.gtkrc-2.0" <<'EOF'
include "/usr/share/themes/Jungla-Aqua/gtk-2.0/gtkrc"
gtk-font-name="Sans 9"
EOF
cat > "$ROOTFS/etc/skel/.config/gtk-3.0/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=Jungla-Aqua
gtk-font-name=Sans 9
gtk-application-prefer-dark-theme=1
EOF
cat > "$ROOTFS/etc/skel/.config/pcmanfm/LXDE/desktop-items-0.conf" <<'EOF'
[*]
wallpaper=/usr/share/backgrounds/jungla.svg
wallpaper_mode=stretch
desktop_bg=#082c32
desktop_fg=#e6fff6
desktop_shadow=#000000
show_wm_menu=0
sort=mtime;ascending;
show_documents=0
show_trash=1
show_mounts=1
EOF
cat > "$ROOTFS/usr/bin/zivnz-session" <<'EOF'
#!/bin/sh
exec /usr/bin/openbox-session
EOF
chmod 0755 "$ROOTFS/usr/bin/zivnz-session"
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
# Jungla is launched only by the system Openbox autostart. The per-user
# autostart starts only the wallpaper/desktop manager, preventing duplicates.
cat > "$ROOTFS/etc/skel/.config/openbox/autostart.sh" <<'EOF'
#!/bin/sh
if ! pidof pcmanfm >/dev/null 2>&1; then
    pcmanfm --desktop >/tmp/jungla-desktop.log 2>&1 &
fi
EOF
chmod 0755 "$ROOTFS/etc/skel/.config/openbox/autostart.sh"
