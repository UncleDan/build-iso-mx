# MX LXQt

LXQt 2.1 on MX Linux, made from the KDE edition: same look, same MX tools,
without the KDE Frameworks, on X11 with Openbox.

**State:** alpha, an unofficial respin. There is no Wayland
session at the login: Debian 13 does not have `lxqt-wayland-session` yet, and the
one made here with labwc stops at a black screen. To work on it, copy
`/usr/share/doc/mxlxqt/lxqt-labwc.desktop` to `/usr/share/wayland-sessions/`.

**Known problem of `MX-25.4.1_LXQt_x64_ALPHA_20261227-1920.iso`:** once installed,
the login proposes "LXQt (Wayland)" and a black screen follows. Choose "LXQt
Desktop" in the list of sessions.

The version is the one of MX Linux plus one more number (25.4.1).

## Build

On a minimal Debian 13 (trixie) with about 40 GB free:

```
git clone -b lxqt-25.4.1 https://github.com/UncleDan/build-iso-mx.git
cd build-iso-mx
sudo ./Tools/prepare-build-host-trixie.sh --no-sign
sudo ./build-iso -a --alpha --user-default defaults-lxqt
```

`defaults-lxqt-sysv` is the variant that starts with sysvinit; it has not been
built yet for this version. Work on Linux: the tree has about 240 symlinks that
Windows file systems lose.

## Choice of the programs

1. Qt programs where a serious one exists.
2. Otherwise the GTK tools that MX already ships in its other editions.
3. Nothing that brings in the KDE Frameworks. What is left of them (about ten
   small libraries) is used by LXQt itself.

| In MX KDE | Here |
|---|---|
| Plasma, KWin | lxqt-session with Openbox (X11) or labwc (Wayland), picom |
| Dolphin | PCManFM-Qt |
| Konsole, Yakuake | QTerminal (it has a drop-down mode) |
| Plasma network, Bluetooth and sound | nm-tray, Blueman, pavucontrol-qt |
| Screen lock of Plasma | XScreenSaver (X11), swaylock (Wayland) |
| Spectacle, Gwenview, Okular | ScreenGrab, LXImage-Qt, qpdfview |
| Skanpage, K3b, Partition Manager | Simple Scan, Xfburn, GParted |
| Kate, KCalc, Filelight, Ark | FeatherPad, Qalculate!, QDirStat, LXQt Archiver |
| System monitor, Discover | qps, MX Package Installer |
| KMail | Thunderbird |

`network-manager-gnome` is there for its connection editor, which nm-tray calls;
its own tray icon is turned off.

### Phone

No program for the phone is installed. KDE Connect works in LXQt too:

```
sudo apt install --no-install-recommends kdeconnect
```

It brings about 140 packages, most of them KDE libraries. Start
`kdeconnect-indicator` for the tray icon, and open ports 1714-1764 (TCP and UDP)
in the firewall.

## Look

| Part | How |
|---|---|
| Login | the `monochrome` theme of MX KDE, copied in `Themes/mxlxqt/sddm` |
| Wallpaper, icons, cursor, Conky | the same as MX KDE |
| Colours | those of MXcomfortbreeze, in `lxqt.conf` |
| Panel | theme `MX-Comfort`: the KDE-Plasma theme of LXQt in dark, made by `theme.sh` |
| Window borders | `Breeze-ob`, which comes with Openbox |
| Buttons and menus | Fusion |
| GTK programs | Breeze |

The login theme is a copy because its package, `desktop-defaults-mx-kde`, depends
on `sddm-theme-breeze`, which needs 150 KDE packages.

For the buttons of KDE too: `sudo apt install kde-style-breeze` (19 KDE
packages more), then choose Breeze in the LXQt appearance settings.

## Notes for who changes this

- `pesky-package.list` installs packages, late in the build; it does not block them.
- `panel.conf` must not have an empty `iconTheme=` key: it hides every icon.
- Launchers in `/etc/skel/Desktop` must be executable, or PCManFM-Qt asks what to
  do with them.
- picom and XScreenSaver must not run on Wayland: they start through `run-if-x11`.
- On Wayland the LXQt settings for shortcuts, input devices and monitors have no
  effect: edit `~/.config/labwc/rc.xml`.
