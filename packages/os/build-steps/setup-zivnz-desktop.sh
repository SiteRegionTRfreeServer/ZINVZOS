#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

echo "Installing the ZIVNZ GNOME desktop and Plymouth branding..."
apt-get update
apt-get install --yes --no-install-recommends \
    gdm3 gnome-shell gnome-session gnome-control-center nautilus gnome-terminal \
    gnome-tweaks gnome-themes-extra \
    gnome-shell-extension-dashtodock \
    gnome-shell-extension-user-theme \
    gnome-shell-extension-blur-my-shell \
    dconf-cli plymouth plymouth-themes imagemagick fonts-cantarell

install -d /usr/share/themes/ZIVNZ/gnome-shell /usr/share/backgrounds/zivnz
install -m 0644 /usr/share/zivnz/branding/gnome-shell.css \
    /usr/share/themes/ZIVNZ/gnome-shell/gnome-shell.css
install -m 0644 /usr/share/zivnz/branding/zivnz-wallpaper.svg \
    /usr/share/backgrounds/zivnz/zivnz-wallpaper.svg

install -d /etc/dconf/profile /etc/dconf/db/local.d
cat > /etc/dconf/profile/user <<'EOF'
user-db:user
system-db:local
EOF

cat > /etc/dconf/db/local.d/00-zivnz <<'EOF'
[org/gnome/desktop/interface]
color-scheme='prefer-dark'
gtk-theme='Adwaita-dark'
icon-theme='Adwaita'
cursor-theme='Adwaita'
font-name='Cantarell 11'
accent-color='purple'
clock-show-weekday=true

[org/gnome/desktop/background]
picture-uri='file:///usr/share/backgrounds/zivnz/zivnz-wallpaper.svg'
picture-uri-dark='file:///usr/share/backgrounds/zivnz/zivnz-wallpaper.svg'
picture-options='zoom'

[org/gnome/desktop/screensaver]
picture-uri='file:///usr/share/backgrounds/zivnz/zivnz-wallpaper.svg'

[org/gnome/shell]
enabled-extensions=['dash-to-dock@micxgx.gmail.com','user-theme@gnome-shell-extensions.gcampax.github.com','blur-my-shell@aunetx']

[org/gnome/shell/extensions/user-theme]
name='ZIVNZ'

[org/gnome/shell/extensions/dash-to-dock]
dock-position='BOTTOM'
dock-fixed=false
autohide=true
intellihide=true
extend-height=false
transparency-mode='FIXED'
background-opacity=0.24
custom-background-color=true
background-color='#171321'
apply-custom-theme=true
EOF
dconf update

PLYMOUTH_DIR=/usr/share/plymouth/themes/zivnz
install -d "$PLYMOUTH_DIR"
install -m 0644 /usr/share/zivnz/branding/zivnz-logo.svg "$PLYMOUTH_DIR/zivnz-logo.svg"
convert -background none -density 144 "$PLYMOUTH_DIR/zivnz-logo.svg" \
    -resize 640x260 -strip "$PLYMOUTH_DIR/zivnz-logo.png"

cat > "$PLYMOUTH_DIR/zivnz.plymouth" <<'EOF'
[Plymouth Theme]
Name=ZIVNZ
Description=ZIVNZ OS boot splash
ModuleName=script

[script]
ImageDir=/usr/share/plymouth/themes/zivnz
ScriptFile=/usr/share/plymouth/themes/zivnz/zivnz.script
EOF

cat > "$PLYMOUTH_DIR/zivnz.script" <<'EOF'
Window.SetBackgroundTopColor(0.035, 0.025, 0.065);
Window.SetBackgroundBottomColor(0.055, 0.035, 0.095);

logo_image = Image("zivnz-logo.png");
logo_sprite = Sprite(logo_image);
logo_sprite.SetX(Window.GetWidth() / 2 - logo_image.GetWidth() / 2);
logo_sprite.SetY(Window.GetHeight() / 2 - logo_image.GetHeight() / 2);
logo_sprite.SetZ(100);
EOF

plymouth-set-default-theme -R zivnz
systemctl set-default graphical.target
systemctl enable gdm3.service

if [ -f /etc/default/grub ]; then
    if grep -q '^GRUB_CMDLINE_LINUX_DEFAULT=' /etc/default/grub; then
        sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"/' /etc/default/grub
    else
        printf '\nGRUB_CMDLINE_LINUX_DEFAULT="quiet splash"\n' >> /etc/default/grub
    fi
fi

apt-get clean
rm -rf /var/lib/apt/lists/*
