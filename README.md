# Pulse for Linux

> **Pulse moved.** Android, Windows, Mac and Linux are together in [Pulse](https://github.com/PR-Shredder/Pulse), and new versions
> come out [there](https://github.com/PR-Shredder/Pulse/releases/latest). This repository stays, so that an older installed Pulse can still find its way.

The packages of [Pulse for PC](https://github.com/PR-Shredder/pulse-pc) for Linux. The code lives there; this
repository only builds and packs it.

Download from [Releases](https://github.com/PR-Shredder/pulse-linux/releases/latest):

| System | File | Install |
|---|---|---|
| Debian, Ubuntu, Mint | `pulse_<version>_amd64.deb` | `sudo apt install ./pulse_*.deb` |
| Arch, CachyOS | `pulse-<version>-1-x86_64.pkg.tar.zst` | `sudo pacman -U pulse-*.pkg.tar.zst` |
| Others | `Pulse-<version>-x86_64.AppImage` | `chmod +x Pulse-*.AppImage`, then run it |

Pulse updates itself when it starts (Settings → About → Update automatically). The packages ask for your
password then, the AppImage doesn't.

New version: release it in pulse-pc first, then put its number in `VERSION` and push to `main`.
