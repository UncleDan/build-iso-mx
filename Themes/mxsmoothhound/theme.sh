#!/bin/bash

THEME_DIR=$(dirname $(readlink -f $0))
source $THEME_DIR/../theme-functions.sh
start_theme "$@"

copy_file grub                       /etc/default/
copy_dir  desktop-base/              /usr/share/desktop-base/   --create
copy_file libuser.conf               /etc/
copy_file modules                    /etc/
copy_file timezone                   /etc/
copy_file lightdm.conf               /etc/lightdm/
copy_file lightdm-gtk-greeter.conf   /etc/lightdm/
copy_file pc-speaker.conf            /etc/modprobe.d/
copy_file 20-thinkpad.conf           /usr/share/X11/xorg.conf.d/ --create
copy_file mx-smoothhound-xorg.desktop    /usr/share/xsessions/        --create
copy_file mx-smoothhound-wayland.desktop /usr/share/wayland-sessions/ --create
copy_file mx-smoothhound-wayland     /usr/local/bin/            --create
copy_file install-vscodium           /usr/local/bin/            --create
copy_file CREDITS                    /usr/share/doc/mx-smoothhound/ --create

[ "$DRY_RUN" ] && exit

ROOT="${PREFIX%/}"
DOTS="$THEME_DIR/dotfiles"
DOC="$ROOT/usr/share/doc/mx-smoothhound"

if [ ! -f "$DOTS/COMMIT" ]; then
    echo "theme.sh: $DOTS is missing, run Tools/get-smoothhound-dotfiles.sh" >&2
    exit 1
fi

chmod 0755 "$ROOT/usr/local/bin/mx-smoothhound-wayland" "$ROOT/usr/local/bin/install-vscodium"
cp "$DOTS/LICENSE" "$DOC/LICENSE.dotfiles"
cp "$DOTS/COMMIT"  "$DOC/dotfiles.commit"

# Both configurations go to /etc/skel, with fonts, icons and cursor for the whole system.
for session in LabWC-1920x1080 Openbox-1920x1080; do
    DESTDIR="$ROOT" sh "$DOTS/$session/install.sh" --skel --no-packages || exit 1
done
rm -f "$ROOT"/etc/skel/.config/*/*.bak-*
# The archives carry the owner they were made with.
chown -R root:root "$ROOT/usr/share/icons/Haiku" "$ROOT/usr/share/icons/capitaine-cursors-light"

# The keyboard is the one of the system (see mx-smoothhound-wayland), not always Italian.
sed -i '/^XKB_DEFAULT_LAYOUT=/d' "$ROOT/etc/skel/.config/labwc/environment"

# Removable drives: the icon shows up only when there is one.
for session in labwc openbox; do
    printf '\n%s\n' 'udiskie --smart-tray >/dev/null 2>&1 &' >> "$ROOT/etc/skel/.config/$session/autostart"
done

# The package hides the installer from the menus. This visible copy is the one that
# live-to-installed removes from the installed system.
mkdir -p "$ROOT/usr/share/applications/antix"
sed -e '/^NoDisplay=/d' -e '/^Categories=/d' -e 's/^Type=.*/&\nCategories=System;/' "$ROOT/usr/share/applications/minstall.desktop" \
    > "$ROOT/usr/share/applications/antix/minstall.desktop"

# Login screen
mkdir -p "$ROOT/usr/share/backgrounds"
cp "$DOTS/LabWC-1920x1080/home/.local/share/backgrounds/mx-smoothhound.png" "$ROOT/usr/share/backgrounds/"

# Say in the build log what is missing, instead of leaving it to the first boot.
for f in /usr/libexec/polkit-mate-authentication-agent-1 \
         /usr/share/xgreeters/lightdm-gtk-greeter.desktop \
         /usr/share/icons/Haiku/index.theme \
         /usr/share/icons/capitaine-cursors-light/index.theme \
         /usr/local/share/fonts/iosevka/Iosevka-Regular.ttf \
         /usr/share/applications/antix/minstall.desktop \
         /etc/skel/.config/labwc/rc.xml /etc/skel/.config/openbox/rc.xml; do
    [ -e "$ROOT$f" ] || echo "theme.sh: WARNING - $f is missing"
done
for p in labwc waybar tofi foot mako swaybg swayidle wlopm wtype grim gammastep nm-applet \
         openbox-session tint2 rofi xterm dunst feh scrot volumeicon xdotool \
         pcmanfm x-www-browser brightnessctl pactl pavucontrol blueman-manager notify-send \
         minstall-launcher mx-snapshot mx-cleanup \
         sylpheed mpv imv-x11 imv-wayland micro udiskie wordgrinder lazygit; do
    [ -e "$ROOT/usr/bin/$p" ] || [ -L "$ROOT/usr/bin/$p" ] || echo "theme.sh: WARNING - program $p is missing"
done

exit
