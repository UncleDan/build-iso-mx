# MX Smoothhound

A very small, unofficial MX Linux respin with two sessions that look and work alike,
to be chosen at the login: **labwc** (Wayland) and **Openbox** (Xorg). Openbox is the
default, because it does not need 3D acceleration.

    Tools/get-smoothhound-dotfiles.sh
    sudo ./build-iso -a --alpha --user-default defaults-smoothhound

- **Configurations:** [UncleDan/dotfiles, branch mx-smoothhound](https://github.com/UncleDan/dotfiles/tree/mx-smoothhound).
- **Programs:** PCManFM, Firefox ESR, a terminal (foot or xterm), volume, network and
  Bluetooth, plus the suggested and optional apps of
  [MX-Smoothhound-app.md](https://github.com/UncleDan/dotfiles/blob/mx-smoothhound/MX-Smoothhound-app.md):
  Sylpheed, mpv, imv, micro, udiskie, TLP, WordGrinder and lazygit.
- **VSCodium** (Code - OSS) is not included because of its size: `install-vscodium` adds
  the repository of the project and installs it.
- **MX tools:** only the installer, MX Snapshot and MX Cleanup, with the packages they
  need. There is no update notifier: `sudo apt update && sudo apt full-upgrade`.
- **Left out:** printing, office suites, file sharing.
  `Template/mxsmoothhound/exclude-chroot.list` has the packages of the other MX
  flavours that are not installed here.
- The installer is in Start, Applicazioni, Sistema. The menus are in Italian.

## Credits

The look and the configuration are inspired by the work of
[Riccardo Palombo](https://riccardo.im) and derived from
[his dotfiles](https://github.com/RiccardoPP/dotfiles) (MIT licence).
