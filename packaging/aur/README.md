# Arch User Repository preparation

This is a source recipe for Arch Linux x86_64. It has not been submitted to the AUR. It uses the distribution's libdvdread and requires the staged install target introduced in 0.4.0.

After publishing a tag matching `VERSION`, run the following as a regular user on Arch with base-devel, git and curl installed:

```sh
bash packaging/aur/prepare.sh
cd packaging/aur/out
makepkg --cleanbuild --syncdeps
namcap PKGBUILD ./*.pkg.tar.zst
```

Install namcap separately for linting. Check the downloaded source and digest against the expected release and the Homebrew source checksum. Test the built package in a clean environment. Check the installed man page, CLI and extraction on a reference DVD.

Before submitting, check for an existing package, add maintainer contact information, and follow the [AUR submission guidelines](https://wiki.archlinux.org/title/AUR_submission_guidelines). Only submit the reviewed PKGBUILD and .SRCINFO. The generator does not publish anything.
