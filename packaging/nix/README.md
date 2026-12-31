# Local Nixpkgs recipe

This draft builds the published dvdnavtex v0.4.0 source. It has not been
submitted to Nixpkgs. The hash covers the unpacked GitHub source tree, so
it differs from the SHA-256 of the compressed Homebrew and AUR archive.

## Build and test

From the repository root with Nix installed, run the following in Bash.
The pinned Nixpkgs revision matches the local validation environment.

```bash
export NIX_PATH="nixpkgs=https://github.com/NixOS/nixpkgs/archive/0a961f2ba865a8881a7689536f72d7a37a9b0c9b.tar.gz"
out=$(nix-build --no-out-link -E '(import <nixpkgs> {}).callPackage ./packaging/nix/package.nix {}')
"$out/bin/dvdnavtex" --version
"$out/bin/dvdnavtex" --help
```

The build checks the installed CLI, manual and handling of an empty directory.
For the extraction test, set `DVD_FIXTURE` to the directory containing
`VIDEO_TS` from the three-title bbb_dvd_creator test DVD, then run

```bash
DVDNAVTEX_EXE="$out/bin/dvdnavtex" DVD_FIXTURE="${DVD_FIXTURE:?Set DVD_FIXTURE first}" bash tests/integration.sh
```

## Upstream review

Copy `package.nix` to `pkgs/by-name/dv/dvdnavtex/package.nix` in a Nixpkgs
checkout. Before submission, add the agreed maintainer to
`maintainers/maintainer-list.nix` and replace the empty `meta.maintainers`
list with a reference to that entry. Check the latest
[contribution guidance](https://github.com/NixOS/nixpkgs/blob/master/pkgs/README.md)
and rebuild against the target branch.

```bash
nixfmt --check pkgs/by-name/dv/dvdnavtex/package.nix
nixpkgs-lint pkgs/by-name/dv/dvdnavtex/package.nix
nix-build . -A dvdnavtex
```
