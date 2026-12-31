# dvdnavtex

Extract DVD titles from a local DVD-Video directory into individual VOB files. The command reports cell boundaries, sector ranges and navigation packet counts. It copies the original sectors without re-encoding the video or audio.

## macOS downloads

Download `dvdnavtex.pkg` and `SHA256SUMS` from the [same release](https://github.com/CraigWatt/dvdnavtex/releases/latest). The universal installer contains both Intel (`x86_64`) and Apple Silicon (`arm64`) code. Earlier installers through v0.3.8 are Apple Silicon only.

Verify the installer from the download directory with `grep '  dvdnavtex.pkg$' SHA256SUMS | shasum -a 256 -c -`. The package installs `/usr/local/bin/dvdnavtex`. It is unsigned and not notarized. You can also [install from Homebrew](https://github.com/CraigWatt/homebrew-dvdnavtex).

## Linux downloads

From [v0.3.8 onward](https://github.com/CraigWatt/dvdnavtex/releases/latest), each release includes two standalone Linux archives. Check `uname -m` and download the matching file and `SHA256SUMS` from the same release.

| Machine | Archive |
| --- | --- |
| `x86_64` | `dvdnavtex-linux-x86_64.tar.gz` |
| `aarch64` or `arm64` | `dvdnavtex-linux-arm64.tar.gz` |

For example, to verify and install the x86_64 build from the download directory, run the following. On ARM64 set `arch=arm64` instead.

```sh
arch=x86_64
name="dvdnavtex-linux-$arch"
grep -F "  $name.tar.gz" SHA256SUMS | sha256sum --check - &&
  tar -xzf "$name.tar.gz" &&
  install -Dm755 "$name/dvdnavtex" "$HOME/.local/bin/dvdnavtex"
```

Run `"$HOME/.local/bin/dvdnavtex" /path/to/custom_dvd` from an empty output directory. The executable statically links musl and libdvdread 6.1.3 and needs no separate DVD library. It targets unencrypted DVD directories. The archive includes source, build instructions in `source/scripts/package-linux.sh`, and dependency notices.

## Build

The build uses a C11 compiler, Make, pkg-config and the installed **libdvdread** development files. It no longer clones VideoLAN repositories or runs Autotools. This addresses the upstream build-system change reported in [issue #2](https://github.com/CraigWatt/dvdnavtex/issues/2).

On macOS, install the Xcode Command Line Tools and then run:

```sh
brew install pkgconf libdvdread
```

On Ubuntu or Debian, run:

```sh
sudo apt-get update
sudo apt-get install build-essential pkg-config libdvdread-dev
```

Build from a checkout:

```sh
git clone https://github.com/CraigWatt/dvdnavtex.git
cd dvdnavtex
make build
```

If discovery fails, check `pkg-config --modversion dvdread`. For a nonstandard installation, add the directory containing `dvdread.pc` to `PKG_CONFIG_PATH`. Run `make clean` before rebuilding after a library change. Old `local_libs/` checkouts are ignored.

## Extract titles

Use an empty output directory with enough space for the copied data. Pass the DVD root containing `VIDEO_TS/VIDEO_TS.IFO` and the title sets. A single VOB file lacks the title table.

```sh
mkdir extracted
cd extracted
../dvdnavtex "/path/to/custom_dvd"
```

A three-title disc produces `title_01.vob`, `title_02.vob` and `title_03.vob` in the current directory. Existing files are preserved. The command returns a nonzero status if any title fails. Successfully written titles remain available.

### Scope

This tool is intended for simple, linear DVD-Video layouts. It resolves each title through its chapter table and copies the contiguous range from the first sector to the last sector of its program chain. It rejects titles spanning multiple program chains. Shared chains, noncontiguous cells, branching and multiple camera angles may include extra material. Packet counts describe the copied sectors. They do not simulate DVD menu commands or playback.

## Integration test

Install FFmpeg (including ffprobe) and dvdauthor using `brew install ffmpeg dvdauthor` or `sudo apt-get install ffmpeg dvdauthor`. From the dvdnavtex repository root, clone the test generator alongside it if needed:

```sh
git clone https://github.com/CraigWatt/bbb_dvd_creator.git ../bbb_dvd_creator
make test
```

Use `make test BBB_DIR=/path/to/bbb_dvd_creator` for another checkout. Allow about 2 GiB of temporary space. The [test](tests/integration.sh) authors a three-title DVD from the generator's Big Buck Bunny sample, compares each extracted VOB byte for byte with the authored file, and checks navigation detection and failure handling. It removes its temporary directory on exit.

[CI](.github/workflows/ci.yml) tests Ubuntu and macOS on native x86_64 and ARM64 runners using a single reference DVD authored on Ubuntu from a pinned generator revision. To reuse a generated DVD locally, run `make test DVD_FIXTURE=/absolute/path/to/custom_dvd`. Each Linux runner also builds a static executable, checks the ELF architecture and dependencies, and repeats the integration test from the extracted release archive. Both Macs test their standalone builds before CI combines them with `lipo` and checks the unpacked installer. Version tags such as `v1.2.3` publish all three packages and their checksums. Windows builds are unverified.

## Homebrew releases

After the tag workflow publishes a release, it calls [Notify Homebrew tap](.github/workflows/notify-tap.yml). Publishing a stable release manually also triggers a check. The [tap](https://github.com/CraigWatt/homebrew-dvdnavtex) discovers the latest stable release independently and tests the new formula before committing it.

The notification uses the `HOMEBREW_TAP_TOKEN` Actions secret in **dvdnavtex**. Scope the fine-grained token to **CraigWatt/homebrew-dvdnavtex** with Actions read and write. When rotating it, run **Notify Homebrew tap** from Actions to check the connection. A failed notification does not undo a published release. The tap also checks hourly.
