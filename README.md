# cxx-cmake-app

A template for C++ applications built with CMake: C++23, CMake 4.3, the
[library template](https://github.com/SherlockInSpace/cxx-cmake-library)'s
`util` and third-party libraries declared through CPM but resolved from the
build environment, a GoogleTest unit tier, a pytest integration tier that runs
the real binary, and optional Tracy profiling.

This is the `example` branch: `app` prints each word it is given as `new` or
`seen`, using `util`'s Bloom filter, on the same setup as
[`main`](https://github.com/SherlockInSpace/cxx-cmake-app), where a new project
starts with a small starter in its place.

This branch is rebased onto `main` whenever `main` changes and is never tagged:
build it from its head or from a commit, because tags and releases are `main`'s.

It is one of four repositories:

- [cxx-cmake-container](https://github.com/SherlockInSpace/cxx-cmake-container)
  builds the images every build runs in, with `util`, spdlog and Tracy installed;
- [cxx-cmake-library](https://github.com/SherlockInSpace/cxx-cmake-library),
  the library template, whose CI workflows this repository calls;
- this repository, the application template;
- [meta-cxx-cmake](https://github.com/SherlockInSpace/meta-cxx-cmake), the Yocto
  layer that packages both for the board.

## Quick start

Builds run inside the `dev` image. From the directory above your checkouts:

```sh
docker run --rm -it -e HOST_UID=$(id -u) -e HOST_GID=$(id -g) \
  -v "$PWD":/work -v cxx-cmake-ccache:/home/dev/.cache/ccache \
  ghcr.io/sherlockinspace/cxx-cmake-container/dev:0.1.7@sha256:d2c70f4362b6b0358ee1ec05f0d05918260528a4ccdd14fc39f367caf07f916c
```

or open the checkout in an editor that supports Dev Containers
(`.devcontainer/devcontainer.json` starts the same image). Then:

```sh
cd /work/cxx-cmake-app
cmake --workflow --preset dev
```

The workflow configures, builds and runs every test, and leaves the binary in
`build/dev/`.

`build/dev/app alpha beta alpha` then prints `new alpha`, `new beta`,
`seen alpha`, and `SPDLOG_LEVEL=debug` adds a log line per word on stderr.

## Presets

| Preset | What it is |
|---|---|
| `dev` | Debug, warnings shown but not fatal. |
| `release` | Release. |
| `ci-debug`, `ci-release` | What CI builds: warnings are errors. |
| `asan-ubsan` | Debug under AddressSanitizer and UBSan. |
| `coverage` | GCC Debug with gcov; its workflow writes the coverage report (see Coverage). |
| `tracy` | RelWithDebInfo with `ENABLE_TRACY` (see Profiling). |
| `target` | Release, cross-compiled for the Yocto target (see Cross-compiling). |
| `target-tracy` | `target` with `ENABLE_TRACY`, RelWithDebInfo (see Profiling). |

Each except `target` and `target-tracy` has a workflow preset, so `cmake
--workflow --preset <name>` configures, builds and tests; build trees go in
`build/<preset>`.

## Dependencies

Every dependency is a `CPMAddPackage`: GoogleTest in `test/unit/CMakeLists.txt`,
the rest in `CMakeLists.txt`, Tracy behind `ENABLE_TRACY`. By default every one
resolves with `find_package` from the image (or a Yocto sysroot) and configure
fails if one is missing: nothing is downloaded. `-DCPM_LOCAL_PACKAGES_ONLY=OFF`
lets CPM fetch what it cannot find, from the release tarball each declaration
names and checks by SHA-256, and `-DCPM_DOWNLOAD_<Name>=ON` fetches that one
even when a local copy exists.

To add one, give it a minimum `VERSION`, a release `URL` and its `URL_HASH`,
link it to `app_core` or the executable, and add it to the container image so
local-only builds find it.

The example uses `util`, the library template's library, and spdlog. For a
change that needs something new in the library, build against a library
checkout on its `example` branch instead of the image's release:

```sh
cmake --preset dev -DCPM_util_SOURCE=/work/cxx-cmake-library
```

CI builds the application both ways, against the image's `util` and against the
library's `example` branch.

## Tests

`ctest --preset dev` runs both tiers; `-L unit` or `-L integration` picks one.

- **Unit** (`test/unit/`, GoogleTest). Everything except `main()` is in the
  `app_core` library, so its modules can be tested directly. Every file in
  `src/` and header in `inc/app/` needs `test/unit/src/<stem>.cpp`, or configure
  fails; a file with nothing to test on its own goes in `APP_TEST_EXEMPT` with
  the reason, as `main` does.
- **Integration** (`test/integration/`, pytest). CTest runs pytest once, passing
  the built binary as `APP_BINARY`, and pytest writes a JUnit file. The tests run
  `app` as a user would and check what it prints. ruff lints the Python, with the
  rules in `pyproject.toml`.

## Coverage

```sh
cmake --workflow --preset coverage
```

builds a GCC Debug tree with `APP_COVERAGE=ON`, which instruments `app_core` and
`main.cpp` (never dependencies or the tests), runs the unit and integration
tiers, and runs gcovr once over `src/` and `inc/`, writing
`build/coverage/coverage/`: `cobertura.xml`, `html/index.html`, the JSON reports
and `summary.md`. The integration tier counts because `main.cpp` only runs
there. It fails when total line coverage is under `APP_COVERAGE_FAIL_UNDER_LINE`
(90%) or any one file is under `APP_COVERAGE_FILE_FLOOR` (80%). Code no test can
reach is fenced with `GCOVR_EXCL_START`/`GCOVR_EXCL_STOP` and a comment saying
why, as `main`'s handler for a failed write to stdout is. CI runs it in the gate
and puts the table on the run's summary page.

## Profiling

`-DENABLE_TRACY=ON` (or the `tracy` preset) builds the application with Tracy
zones: `APP_ZONE;` at the top of a scope and `APP_FRAME;` at the end of a round
of work, both from `src/profiling.hpp`. With the option off they compile to
nothing and Tracy is not a dependency. Run the binary with the Tracy profiler or
`tracy-capture` listening to record a trace. An application is the final
binary, so whether it ships with zones is its own decision.

To profile on a board, build with `target-tracy` in the `yocto` image (see
Cross-compiling) and copy `build/target-tracy/app` to a board whose image has
the `tracy` package from meta-cxx-cmake. Tracy there is built on demand: the
app records nothing until something connects. Start the app on the board, then
capture from the dev image and open the file in the Tracy profiler:

```sh
tracy-capture -a <board-address> -o app.tracy
```

`tracy-capture` and the board's Tracy have to be the same release, 0.15.0.
Function names in call stacks need the debug packages on the board, since
Yocto strips binaries; zones and timings work without them.

## Cross-compiling

The container's `yocto` image has the meta-cxx-cmake SDK. Source its
environment, then use the `target` preset. The SDK sets
`CMAKE_TOOLCHAIN_FILE`, so the preset names no toolchain file, and it is
only available in the SDK environment:

```sh
. "$YOCTO_SDK_ENV"
cmake --preset target
cmake --build --preset target
```

What lands in `build/target` is for the layer's qemuarm64 machine and runs
only on aarch64 hardware, so there is no test preset for it. The unit tests
are built; the integration tier is left out of cross builds.

## CI

`.github/workflows/ci.yml` calls the library template's `_gate.yml` at a release
tag: gcc and clang in Debug and Release running both tiers, ASan and UBSan,
clang-tidy and clang-format, in the container image named by digest. Next to it
are this repository's own jobs: the `tracy` build, the `target` and
`target-tracy` builds in the `yocto` image, and ruff. `post-merge.yml` runs the
library's `_full.yml` on every push to `main`, including native arm64, and
weekly, when `_weekly.yml` opens an issue if it fails. Every commit in a pull
request is linted as a Conventional Commit.

`util.yml` checks the example's `util` both ways: resolved from the image, and
built from the library's `example` branch.

## Manual pins

The images and the library tag are the references to move by hand: take the
new version and the `ci`, `dev` and `yocto` digests from cxx-cmake-container's
release notes, and the new library tag from its releases, and change every
reference, in the workflows, the devcontainer and this README, in one pull
request.

## Releases

`.github/workflows/release.yml` runs release-please on every push to `main`. It
keeps one rolling pull request that adds the `feat`, `fix`, `perf`, `build` and
`revert` commits since the last release to `CHANGELOG.md` and writes the next
version into `project(VERSION ...)` in `CMakeLists.txt`. Merging it tags
`vX.Y.Z` and creates the GitHub Release. Until 1.0 a breaking change bumps the
minor, like a `feat`.

The workflow needs a fine-grained personal access token in the
`RELEASE_PLEASE_TOKEN` secret: GitHub runs no workflows on a pull request made
with a workflow's own token, so the gate would never run on the release pull
request. Create the token under Settings > Developer settings > Personal access
tokens > Fine-grained tokens, for this repository, with Contents, Pull requests
and Issues read and write, then run `gh secret set RELEASE_PLEASE_TOKEN`.

## Files

What each file is for, and whether a project normally edits it:

| Path | What it is | Edit it? |
|---|---|---|
| `src/`, `inc/app/`, `test/unit/src/` | The application: `main.cpp` for arguments and output, the rest in `app_core` with its unit tests. A new file needs no CMake change. | Yes |
| `test/integration/` | pytest running the built binary; `conftest.py` has the fixtures. | Yes, for what a user sees |
| `src/profiling.hpp` | The `APP_ZONE` and `APP_FRAME` macros. | No |
| `CMakeLists.txt` | The targets, the dependencies, `ENABLE_TRACY`, the coverage floors. | To add a dependency or an option |
| `CMakePresets.json`, `test/CMakeLists.txt`, `test/*/CMakeLists.txt` | The presets and the test tiers. | Rarely |
| `.github/workflows/`, `.devcontainer/devcontainer.json` | CI and the dev container. | For a new image version or library tag ("Manual pins") |
| `.clang-format`, `.clang-tidy`, `.editorconfig`, `pyproject.toml`, `commitlint.config.mjs` | House style and the checks that hold it. | To change the rules |
| `cmake/CPM.cmake`, `cmake/coverage-report.cmake` | CPM itself and the coverage script. | No; CPM by release |
| `release-please-config.json`, `.release-please-manifest.json`, `CHANGELOG.md` | Releases. release-please writes the manifest and the changelog. | No |
| `LICENSE`, `LICENSES/`, `REUSE.toml`, `THIRD_PARTY_NOTICES.md` | Licensing. | When you vendor code |
| `README.md`, `CONTRIBUTING.md`, `AGENTS.md` | This manual, how changes land, the same rules for coding agents. | Yes, keep them true |

## Repository settings

A new repository needs these once:

- **Rebase merging only**, so every commit lands as it was reviewed:
  `gh repo edit --enable-rebase-merge --enable-merge-commit=false --enable-squash-merge=false`.
- **The `RELEASE_PLEASE_TOKEN` secret**, as "Releases" describes.
- **A ruleset on `main`** (Settings > Rules > Rulesets) that requires a pull
  request and the gate's checks, once a first pull request has run them.
