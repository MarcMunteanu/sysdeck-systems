# SysDeck systems

The Linux systems that the SysDeck app for Android downloads, and how the parts of it under the GPL are built.

## Systems

The files in [Releases](../../releases) are the official arm64 container images, byte for byte. `build.py` downloads them from their authors and checks them against these digests, which the app checks again.

| File | From | SHA-256 | Source code |
|---|---|---|---|
| `ubuntu-24.04-aarch64.tar.gz` | [library/ubuntu](https://hub.docker.com/_/ubuntu) | `db78941d81a270f80f15ffc644e865daabc6aad876ce406accb07346f1eebd5d` | [Launchpad](https://launchpad.net/ubuntu/noble/+source) |
| `debian-13-aarch64.tar.gz` | [library/debian](https://hub.docker.com/_/debian) | `9ecb652be573c707bd41b8b97f2597c2edd52a5ca421b966f5c8fc8a118ba6ed` | [sources.debian.org](https://sources.debian.org) |
| `kali-2026.4-aarch64.tar.gz` | [kalilinux/kali-rolling](https://hub.docker.com/r/kalilinux/kali-rolling) | `fe494a51cd7e7355154b4dfdcfbed000a9804aac47b088aeef273cfc0670b10c` | [GitLab](https://gitlab.com/kalilinux/packages) |

Each program inside keeps its own licence, whose text is in `/usr/share/doc`. The exact source of a package is also available from inside the system with `apt-get source`, once `deb-src` is enabled.

SysDeck is not made, endorsed or supported by these projects. Ubuntu is a trademark of Canonical Ltd. Debian is a trademark of Software in the Public Interest, Inc. Kali Linux ™ is a trademark of OffSec. Linux® is the registered trademark of Linus Torvalds.

## PRoot

`native/build-proot.sh` builds the PRoot inside the app, unmodified, from [termux/proot](https://github.com/termux/proot) at commit `99b8563e8ed3aa05470578ad1336c4e0c2a1be87`, with talloc 2.4.2. The files in `native/` are under the GPL-2.0-or-later, like PRoot.

```bash
ANDROID_NDK=/path/to/ndk native/build-proot.sh
```
