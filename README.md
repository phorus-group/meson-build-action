# meson-build-action

[![GitHub license](https://img.shields.io/badge/license-Apache%20License%202.0-blue.svg?style=flat)](https://www.apache.org/licenses/LICENSE-2.0)

GitHub Action that builds a Meson project on a macOS runner, once per cross file, and uploads the
result.

---

## Table of contents

- [What this action does](#what-this-action-does)
- [Usage](#usage)
- [Inputs](#inputs)
- [Building and contributing](#building-and-contributing)

---

## What this action does

- Installs `meson`, `ninja`, `cmake` and the Homebrew packages of `brew-packages`.
- With `llvm-pin`, builds the core libraries of that tag of `llvm-project` for `llvm-arch`, with no
  code generator and no tools, keeps them in the Actions cache, and passes their path to the Meson
  option `llvm-option`.
- Runs `meson setup`, `meson compile` and, with `install-directory`, `meson install` once per cross
  file of `cross-files`, each in `<build-directory>/<cross file name>`, or once for the runner
  itself when `cross-files` is empty.
- Writes the result, the build time and the free disk space to the step summary.
- Packs `install-directory`, or the build directory without it, into `<artifact-name>.tar` and
  uploads it as the artifact `artifact-name`.

The shell lines use options that BSD and GNU tools share, and run with the `bash` 3.2 of macOS.

## Usage

```yaml
- uses: phorus-group/meson-build-action@main
  with:
    brew-packages: pkg-config
    cross-files: cross-arm64.txt cross-x86_64.txt
    meson-options: -Dtests=false
    llvm-pin: llvmorg-<version>
    llvm-option: llvm_path
    install-directory: dist
```

## Inputs

| Input | Default | What it sets |
|---|---|---|
| `working-directory` | `.` | Directory with `meson.build` |
| `brew-packages` | | Homebrew packages installed after Meson, Ninja and CMake |
| `cross-files` | | Cross files, each built on its own, empty for one build for the runner |
| `native-file` | | Meson native file for the build machine |
| `meson-options` | | Options passed to `meson setup` |
| `build-type` | `release` | Meson build type |
| `llvm-pin` | | Tag of `llvm-project` to build, empty for none |
| `llvm-arch` | `x86_64` | Architecture of that LLVM build |
| `llvm-option` | | Meson option that gets the LLVM path, needed with `llvm-pin` |
| `build-directory` | `build` | Directory of the builds, relative to `working-directory` |
| `install-directory` | | Prefix of `meson install`, which runs only when this is set |
| `artifact-name` | `meson-build` | Name of the uploaded artifact |

## Building and contributing

`tests/run.sh` runs the build script on the fixture project in `tests/fixture`, once without and
once with two cross files.

## Authors and acknowledgment

Developed and maintained by the [Phorus Group](https://phorus.group) team.
