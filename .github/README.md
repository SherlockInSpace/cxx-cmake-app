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
