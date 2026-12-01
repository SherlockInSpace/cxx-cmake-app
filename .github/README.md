# cxx-cmake-app

A template for C++ applications built with CMake: C++23, CMake 4.3,
dependencies declared through CPM but resolved from the build environment, a
GoogleTest unit tier, a pytest integration tier that runs the real binary,
optional Tracy profiling, and cross-compiling for the Yocto target.

`main` is the setup with a starter application: a `greet` function with its
unit test, a `main.cpp` that prints its greeting, and an integration test.
[README.md](https://github.com/SherlockInSpace/cxx-cmake-app/blob/main/README.md)
is the manual a new project gets. The
[`example`](https://github.com/SherlockInSpace/cxx-cmake-app/tree/example)
branch puts a real application in the starter's place: it prints each word it
is given as `new` or `seen`, using the library template's `util` and spdlog.

It is one of four repositories:

- [cxx-cmake-container](https://github.com/SherlockInSpace/cxx-cmake-container)
  builds the images every build runs in, with `util`, spdlog and Tracy installed;
- [cxx-cmake-library](https://github.com/SherlockInSpace/cxx-cmake-library),
  the library template, whose CI workflows this repository calls;
- this repository, the application template;
- [meta-cxx-cmake](https://github.com/SherlockInSpace/meta-cxx-cmake), the Yocto
  layer that packages both for the board.

## The example branch

`example` is `main` plus one commit that puts the example in the starter's
place, rebased onto `main` whenever `main` changes. A change to the setup goes
to `main` first; a change to the example is a pull request into `example`. Pull
requests into either branch run the gate, and pushes to either run the full
suite. Tags, releases and the weekly run are `main`'s, so build the example
from the head of `example` or from a commit, never from a tag.

## Starting a project

Click **Use this template**, leave "Include all branches" off, and give the
repository a name and a one-line description. The copy's first push runs
`.github/workflows/new-project.yml`, which runs
`.github/new-project/new-project.sh` on it:

- `app` becomes the repository's name (`my-app` becomes `my_app`, at most 32
  characters) where it names the project: the CMake project, the executable,
  the C++ namespace, `inc/app/`, `app_core`, `APP_ZONE`;
- the description goes into `project()` and README.md, and the copyright lines
  get this year and the name of whoever created the repository;
- the version starts again at 0.1.0, and what is about this repository rather
  than the project is left out: this page, `CHANGELOG.md` and the tool itself
  (`.github/new-project/files` lists them).

The workflow then builds and tests the result, force-pushes it as the
repository's only commit under the creator's name, and cancels the runs the
copied commit started. That takes a few minutes; clone after it finishes.

Workflow files are copied byte for byte, because GitHub refuses a push from a
workflow's own token that creates or changes one, so none of them names `app`.
CI makes a project from every pull request into `main`, builds, tests and lints
it, and cross-compiles it in the `yocto` image.

To make a project without the button, run the script from a checkout. It
writes the new directory and changes nothing else:

```sh
.github/new-project/new-project.sh --owner <github-user-or-org> \
  --description "What it does." ../my-app
```

Then work through "Repository settings" in the new project's README.
