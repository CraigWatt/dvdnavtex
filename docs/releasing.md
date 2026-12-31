# Release checklist

1. Set `VERSION` to the intended stable version without a leading v. Check the CLI, manual, changelog and download instructions against the actual contents.
2. Run `make test`, `make coverage` and a staged install. Verify all native CI jobs and the universal installer on the proposed commit.
3. Confirm that matching source, build scripts, licence texts and dependency notices are available for each distributed binary. Check the macOS static library versions alongside the source for the release.
4. Publish an annotated tag matching `v$(cat VERSION)` on the verified commit. CI rebuilds each architecture, checks the tag, packages the archives and installer and publishes `SHA256SUMS`. Verify each download against the manifest.
5. Check the [Homebrew update](https://github.com/CraigWatt/homebrew-dvdnavtex/actions/workflows/update.yml). The notification uses the `HOMEBREW_TAP_TOKEN` secret in dvdnavtex. Limit it to Actions read and write on CraigWatt/homebrew-dvdnavtex. The tap also checks hourly. After a token rotation use the Notify Homebrew tap workflow to test the connection.
6. Prepare the [AUR files](../packaging/aur/README.md) from the published archive and test them in a clean Arch environment.

The [social preview](assets/social-preview.png) is a 1280×640 PNG. Select it under repository Settings → General → Social preview. GitHub does not infer that setting from the committed file.
