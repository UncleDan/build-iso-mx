#!/bin/bash

THEME_DIR=$(dirname $(readlink -f $0))
source $THEME_DIR/../theme-functions.sh
start_theme "$@"

mkdir -p /etc/skel/.local/share/applications/
copy_file grub                  /etc/default/
copy_dir desktop-base/          /usr/share/desktop-base/    --create
copy_dir extra/                 /usr/share/fonts/extra      --create
copy_file libuser.conf          /etc/
copy_file modules               /etc/
copy_file timezone              /etc/
copy_file sddm.conf             /etc/
copy_file pc-speaker.conf       /etc/modprobe.d/
copy_file desktop.data          /usr/share/boot-menus/
copy_file desktop.menu          /usr/share/boot-menus/
copy_file 20-thinkpad.conf      /usr/share/X11/xorg.conf.d/
copy_file yad-icon-browser.desktop /etc/skel/.local/share/applications/ --create
copy_file plymouthd.conf        /etc/plymouth/  --create
copy_file ufw.conf              /etc/ufw/       --create
copy_file zramswap.service      /etc/systemd/system/

# LXQt defaults for the live user and for every new account.
copy_dir  skel-config/          /etc/skel/.config/          --create
copy_dir  sddm/                 /usr/share/sddm/themes/     --create
copy_dir  palettes/             /usr/share/lxqt/palettes/   --create
copy_file conky.desktop         /etc/skel/.config/autostart/ --create
copy_file gtkrc-2.0             /etc/skel/
copy_file lxqt-mimeapps.list    /etc/xdg/                   --create
# Not offered at the login. SDDM lists Wayland sessions first and, on a new
# system, starts the first one: the user got this unfinished session, a black
# screen, instead of the X11 one.
copy_file lxqt-labwc.desktop    /usr/share/doc/mxlxqt/ --create
copy_file run-if-x11            /usr/local/bin/ --create
copy_file trust-desktop-icons   /usr/local/bin/ --create

ROOT="${PREFIX%/}"
SKEL="$ROOT/etc/skel/.config"

chmod 0755 "$ROOT/usr/local/bin/run-if-x11" "$ROOT/usr/local/bin/trust-desktop-icons" "$SKEL/labwc/autostart"
mv -f "$ROOT/etc/skel/gtkrc-2.0" "$ROOT/etc/skel/.gtkrc-2.0"

#---------------------------------------------------------------------------
# The panel: LXQt's own KDE-Plasma theme in the dark colours that MX KDE
# gives to its panel (mx-comfort-breeze-dark), with the blue of MX.
#---------------------------------------------------------------------------
themes="$ROOT/usr/share/lxqt/themes"
if [ -d "$themes/KDE-Plasma" ]; then
    rm -rf "$themes/MX-Comfort"
    cp -r "$themes/KDE-Plasma" "$themes/MX-Comfort"
    sed -i -E \
        -e 's/rgba?\((240, 240, 240)/rgba(49, 54, 59/g' \
        -e 's/rgba\(49, 54, 59\)/rgb(49, 54, 59)/g' \
        -e 's/rgba\(54, 54, 54/rgba(239, 240, 241/g' \
        -e 's/rgba\(155, 155, 155/rgba(90, 97, 103/g' \
        -e 's/rgba\(190, 190, 190/rgba(71, 80, 87/g' \
        -e 's/rgba\(210, 210, 210/rgba(60, 66, 72/g' \
        -e 's/rgba\(30, 145, 255/rgba(18, 102, 249/g' \
        -e 's/#1e91ff|#2878c8|#74a5f0/#1266f9/g' \
        -e 's/#313639|#000000|color: black/@&/g' \
        -e 's/@color: black/color: #eff0f1/g' \
        -e 's/@#[0-9a-f]{6}/#eff0f1/g' \
        -e 's/#f0f0f0/#31363b/g; s/#eaeaea/#2a2e32/g' \
        -e 's/#9b9b9b/#5a6167/g; s/#DEDEDE/#4d565d/g' \
        -e 's/background: white/background: #232629/' \
        "$themes/MX-Comfort"/*.qss
    # The dark arrows and ticks would vanish on the dark panel.
    find "$themes/MX-Comfort" -type f -name '*.svg' -exec \
        sed -i -E 's/#(313639|4d4d4d|000000|000)\b/#eff0f1/g' {} +
    # Task buttons: the active window is filled with blue, as in MX KDE.
    cat >> "$themes/MX-Comfort/lxqt-panel.qss" <<'QSS'

#TaskBar QToolButton {
    margin: 0px 1px;
    border-top: 2px solid transparent;
    color: rgba(239, 240, 241, 85%);
}

#TaskBar QToolButton:on {
    border-top: 2px solid #1266f9;
    background: rgba(18, 102, 249, 45%);
    color: #ffffff;
}

#MainMenu, #FancyMenu {
    qproperty-icon: url(/usr/share/icons/mxfcelogo-rounded.png);
}
QSS
    echo "theme.sh: LXQt theme MX-Comfort made from KDE-Plasma"
else
    echo "theme.sh: WARNING - no KDE-Plasma theme of LXQt, the panel will be plain"
fi

#---------------------------------------------------------------------------
# Window borders: Breeze-ob comes with openbox and has the title colours of
# MX KDE. labwc reads the same theme (see labwc/rc.xml).
#---------------------------------------------------------------------------
rc="$ROOT/etc/xdg/openbox/rc.xml"
if [ -f "$rc" ] && [ -d "$ROOT/usr/share/themes/Breeze-ob/openbox-3" ]; then
    mkdir -p "$SKEL/openbox"
    sed -e 's|<name>Clearlooks</name>|<name>Breeze-ob</name>|' \
        -e 's|<name>sans</name>|<name>Noto Sans</name>|' \
        -e 's|<size>[89]</size>|<size>10</size>|' \
        -e 's|<number>4</number>|<number>2</number>|' \
        -e 's|<name>Konqueror</name>|<name>PCManFM-Qt</name>|' \
        -e 's|<command>kfmclient openProfile filemanagement</command>|<command>pcmanfm-qt</command>|' \
        "$rc" > "$SKEL/openbox/rc.xml"
    echo "theme.sh: window borders set to Breeze-ob"
else
    echo "theme.sh: WARNING - Breeze-ob not found, openbox keeps its defaults"
fi

# Desktop launchers (the MX installer icon) must be executable, otherwise
# PCManFM-Qt asks "execute or open?" on every click.
if [ -d "$ROOT/etc/skel/Desktop" ]; then
    chmod 0755 "$ROOT"/etc/skel/Desktop/*.desktop 2>/dev/null
    echo "theme.sh: marked /etc/skel/Desktop launchers executable"
fi

# Desktop wallpaper: the MX 25 default, which the login screen shows as well.
wp=/usr/share/backgrounds/default25.png
sed -i "s|^Wallpaper=.*|Wallpaper=$wp|" "$SKEL/pcmanfm-qt/lxqt/settings.conf"

# Say in the build log what is missing, instead of leaving it to the first boot.
for f in "$wp" \
         /usr/share/icons/Papirus-mxblue \
         /usr/share/icons/breeze_cursors \
         /usr/share/icons/mxfcelogo-rounded.png \
         /usr/share/themes/Breeze \
         /usr/share/sddm/themes/monochrome/Main.qml \
         /usr/share/xsessions/lxqt.desktop; do
    [ -e "$ROOT$f" ] || [ -L "$ROOT$f" ] || echo "theme.sh: WARNING - $f is missing"
done

exit
