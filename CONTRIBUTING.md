# Contributing to dvdnavtex

For a bug report, include the version, operating system, CPU architecture, command and expected output. A small generated DVD that reproduces the problem is especially useful. Please omit personal paths and commercial media. Report sensitive issues using [SECURITY.md](SECURITY.md).

## Test a checkout

Follow the [build instructions](README.md#build-from-source). Install FFmpeg, ffprobe and dvdauthor with `brew install ffmpeg dvdauthor` or `sudo apt-get install ffmpeg dvdauthor`. Allow about 2 GiB of temporary space.

```sh
git clone https://github.com/CraigWatt/bbb_dvd_creator.git ../bbb_dvd_creator
make test
```

Set `BBB_DIR` if the generator is elsewhere. To reuse an existing reference DVD from the generator, run `make test DVD_FIXTURE=/absolute/path/to/custom_dvd`. This skips authoring and works offline without the generator checkout. Tests expect three title sets with a single VOB each. They cover CLI arguments, title counts, NAV detection, byte equality, missing input and overwrite protection.

## Measure coverage

Use matching Clang, llvm-profdata and llvm-cov versions. On macOS the script finds the LLVM tools through xcrun. On Ubuntu install clang and llvm. You can set `CLANG`, `LLVM_PROFDATA` and `LLVM_COV` to versioned binaries.

```sh
make coverage
```

The same `BBB_DIR` and `DVD_FIXTURE` options apply. The instrumented build runs in a temporary directory. Open `coverage/index.html` for per-line results or read `coverage/summary.txt`. Coverage measures the C extractor only.

## Pull requests

Keep changes focused. Include a regression test for fixes, explain any changes to output or exit status, and update the manual and changelog for user-facing changes. Run `make test` and `git diff --check`. Contributions are accepted under the [project licence](README.md#licence).

See [release notes for maintainers](docs/releasing.md) and [Arch packaging](packaging/aur/README.md).
