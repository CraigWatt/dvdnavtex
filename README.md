<img src="docs/assets/logo.svg" width="86" alt="">

# dvdnavtex

**Extract one VOB per DVD title without re-encoding.** Point dvdnavtex at a local DVD-Video directory to copy the original video and audio and inspect the cell boundaries, sector ranges and navigation packet counts.

[![Build and test](https://github.com/CraigWatt/dvdnavtex/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/CraigWatt/dvdnavtex/actions/workflows/ci.yml)
[![Latest release](https://img.shields.io/github/v/release/CraigWatt/dvdnavtex)](https://github.com/CraigWatt/dvdnavtex/releases/latest)
[![Homebrew tap](https://img.shields.io/badge/Homebrew-tap-FBB040?logo=homebrew&logoColor=white)](https://github.com/CraigWatt/homebrew-dvdnavtex)
[![Licence](https://img.shields.io/badge/licence-GPL--2.0--or--later-315f95)](LICENSE)

## Quick start

On macOS with [Homebrew](https://brew.sh/), install from the project's tap:

```sh
brew install craigwatt/dvdnavtex/dvdnavtex
```

Alternatively, [download a macOS or Linux build](https://github.com/CraigWatt/dvdnavtex/releases/latest) or [build from source](#build-from-source).

Start in an empty output directory. Replace the example path with the folder **containing** `VIDEO_TS`.

```sh
mkdir titles && cd titles
dvdnavtex "/path/to/custom_dvd"
```

Selected output from the [Big Buck Bunny test DVD](https://github.com/CraigWatt/bbb_dvd_creator):

```text
Number of Titles: 3
Title 1: sectors 0-58488, 351 NAV packets -> title_01.vob
Title 2: sectors 0-58514, 352 NAV packets -> title_02.vob
Title 3: sectors 0-77397, 349 NAV packets -> title_03.vob
```

Existing files are preserved. If any title fails, dvdnavtex exits with a nonzero status and keeps completed files. Allow space for the copied titles. A single VOB lacks the title table required for extraction.

## Downloads

Check `uname -m` on Linux. Download the matching file and `SHA256SUMS` from the [same release](https://github.com/CraigWatt/dvdnavtex/releases/latest).

| System | Download | Installation |
| --- | --- | --- |
| macOS Intel or Apple Silicon | `dvdnavtex.pkg` | Universal since v0.3.9. Installs to `/usr/local/bin`. Unsigned and not notarized. |
| Linux x86_64 | `dvdnavtex-linux-x86_64.tar.gz` | Standalone executable |
| Linux aarch64 or arm64 | `dvdnavtex-linux-arm64.tar.gz` | Standalone executable |

Verify the Mac installer before opening it:

```sh
grep '  dvdnavtex.pkg$' SHA256SUMS | shasum -a 256 -c -
```

On Linux, run from the download directory. Set `arch=arm64` for ARM machines.

```sh
arch=x86_64
name="dvdnavtex-linux-$arch"
grep -F "  $name.tar.gz" SHA256SUMS | sha256sum --check - &&
  tar -xzf "$name.tar.gz" &&
  install -Dm755 "$name/dvdnavtex" "$HOME/.local/bin/dvdnavtex"
```

Use `"$HOME/.local/bin/dvdnavtex"` if that directory is outside your PATH.

## Supported layouts

Use unencrypted, linear DVD-Video directories. Each title is mapped through its chapter table to a program chain. The extractor copies the contiguous sector range covering that chain's cells. It rejects titles spanning multiple chains. Shared chains, gaps, branching and camera angles can include extra material. NAV counts describe the copied sectors. They do not simulate playback.

## Build from source

Install a C11 compiler, Make, pkg-config and libdvdread development files. On macOS install the Xcode Command Line Tools and run `brew install pkgconf libdvdread`. On Debian or Ubuntu run `sudo apt-get install build-essential pkg-config libdvdread-dev`.

```sh
git clone https://github.com/CraigWatt/dvdnavtex.git
cd dvdnavtex
make
./dvdnavtex --help
./dvdnavtex --version
make install PREFIX="$HOME/.local"
```

The flags and [manual page](docs/dvdnavtex.1) are new in the v0.4.0 development tree. For packaging use `make install PREFIX=/usr DESTDIR="$PWD/stage"`. If the build cannot find libdvdread, check `pkg-config --modversion dvdread`.

## Testing and contributions

[CI](https://github.com/CraigWatt/dvdnavtex/actions/workflows/ci.yml) compares every extracted title byte for byte against a generated DVD on native Intel and ARM64 runners for Linux and macOS. The Ubuntu x86_64 job publishes a coverage summary and an HTML report in the `extractor-coverage` artifact.

[Contributing and test instructions](CONTRIBUTING.md) · [Report a bug](https://github.com/CraigWatt/dvdnavtex/issues/new/choose) · [Security](SECURITY.md) · [Changelog](CHANGELOG.md)

## Licence

Copyright © 2024–2026 Craig Watt. Licensed under the [GNU General Public License, version 2](LICENSE) or, at your option, any later version (`GPL-2.0-or-later`). Third-party libraries and test media retain their own licences.
