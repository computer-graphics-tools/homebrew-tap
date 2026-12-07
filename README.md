# homebrew-tap

[![test](https://github.com/computer-graphics-tools/homebrew-tap/actions/workflows/test.yml/badge.svg)](https://github.com/computer-graphics-tools/homebrew-tap/actions/workflows/test.yml)
[![bump](https://github.com/computer-graphics-tools/homebrew-tap/actions/workflows/bump.yml/badge.svg)](https://github.com/computer-graphics-tools/homebrew-tap/actions/workflows/bump.yml)

This repository contains Homebrew formulae for graphics and GPU tools. At the moment it only has one, for the
[Slang](https://github.com/shader-slang/slang) shader compiler.

## shader-slang

Slang is not in homebrew-core. The formula downloads the prebuilt archive from the Slang GitHub releases instead of
compiling it, so the install only takes a few seconds. It installs `slangc`, `slangd`, the Slang libraries and headers.

```sh
brew install computer-graphics-tools/tap/shader-slang
```

It works on macOS and Linux, on both arm64 and x86_64.

If you build a project which links against Slang, for example with the
[`shader-slang`](https://crates.io/crates/shader-slang) Rust crate, set `SLANG_DIR` to the install prefix:

```sh
export SLANG_DIR="$(brew --prefix shader-slang)"
```

### Updates

There is a [GitHub Action](.github/workflows/bump.yml) which runs once a day and checks for a new Slang release. If
there is one, it updates the version and the checksums in the formula, installs it on a macOS runner, runs
`brew test` and pushes the commit to `main`. After that you can upgrade as usual:

```sh
brew update && brew upgrade shader-slang
```

### Code signing on macOS

Homebrew changes the install names of the dylibs when it installs a package. This breaks the original code signatures
of Slang, and `slangc` then fails to start, since macOS will not load `libslang-compiler.dylib` with a signature from a
different team. To fix this the formula re-signs all binaries and libraries with an ad hoc signature after installing.

Please open an issue if something does not work for you.

## License

The formulae are released under the [MIT license](LICENSE). Slang is licensed under Apache-2.0 with LLVM exception.
