# Changelog

## [0.2.1](https://github.com/SherlockInSpace/cxx-cmake-app/compare/v0.2.0...v0.2.1) (2026-12-01)


### Bug Fixes

* **ci:** cancel the copied commit's runs in a private copy and skip its release ([3ca1c52](https://github.com/SherlockInSpace/cxx-cmake-app/commit/3ca1c524fd93b96f35643a016452f6133777e5cb)), closes [#45](https://github.com/SherlockInSpace/cxx-cmake-app/issues/45)

## [0.2.0](https://github.com/SherlockInSpace/cxx-cmake-app/compare/v0.1.1...v0.2.0) (2026-12-01)


### Features

* a starter in place of the example, which moves to the example branch ([7665c9b](https://github.com/SherlockInSpace/cxx-cmake-app/commit/7665c9b9d03b28eebf14233cc3e13ed65403bf29)), closes [#38](https://github.com/SherlockInSpace/cxx-cmake-app/issues/38)
* rename the starter when a repository is made from the template ([d7614e9](https://github.com/SherlockInSpace/cxx-cmake-app/commit/d7614e99f93005a8fff07e5deceed69490dfe8d8)), closes [#38](https://github.com/SherlockInSpace/cxx-cmake-app/issues/38)

## [0.1.1](https://github.com/SherlockInSpace/cxx-cmake-app/compare/v0.1.0...v0.1.1) (2026-11-25)


### Build

* **cmake:** target preset for the yocto image ([9d2a58d](https://github.com/SherlockInSpace/cxx-cmake-app/commit/9d2a58d520bed05bb85bcd0cb1a8e5bd8537071f)), closes [#14](https://github.com/SherlockInSpace/cxx-cmake-app/issues/14)
* **cmake:** target-tracy preset ([f9eb922](https://github.com/SherlockInSpace/cxx-cmake-app/commit/f9eb9222b2135a18e4925f1906784c47dfc27c9e)), closes [#36](https://github.com/SherlockInSpace/cxx-cmake-app/issues/36)

## 0.1.0 (2026-11-24)


### Features

* ENABLE_TRACY option (default OFF) ([f99a9ce](https://github.com/SherlockInSpace/cxx-cmake-app/commit/f99a9cecf14740e3ebc3a4b4ffa5137224f28fe2)), closes [#10](https://github.com/SherlockInSpace/cxx-cmake-app/issues/10)
* seed application template placeholder ([15722db](https://github.com/SherlockInSpace/cxx-cmake-app/commit/15722db2a0207e833e71889e0fe1e358686a9015))


### Bug Fixes

* **app:** catch exceptions in main and walk argv without indexing ([8ee7e37](https://github.com/SherlockInSpace/cxx-cmake-app/commit/8ee7e37677838c8589d982adbc48dc66b34a52b6)), closes [#9](https://github.com/SherlockInSpace/cxx-cmake-app/issues/9)
* **app:** index argv inside the loop ([8e7eacd](https://github.com/SherlockInSpace/cxx-cmake-app/commit/8e7eacd787de358cbd6931ff092ff4d57ca1deb9)), closes [#4](https://github.com/SherlockInSpace/cxx-cmake-app/issues/4)


### Build

* **cmake:** consume util from the image baseline with the local-checkout override ([55215b9](https://github.com/SherlockInSpace/cxx-cmake-app/commit/55215b9030859e826195b03afcc282ea614b981d)), closes [#7](https://github.com/SherlockInSpace/cxx-cmake-app/issues/7)
* **cmake:** modernise — C++23, CMake 4.3, explicit sources, presets, warnings target, CPM vendored ([e5e5b0c](https://github.com/SherlockInSpace/cxx-cmake-app/commit/e5e5b0c25d5e233f1aa20daa14003c2ab381921f)), closes [#5](https://github.com/SherlockInSpace/cxx-cmake-app/issues/5)
* **cmake:** spdlog via CPM ([a53424d](https://github.com/SherlockInSpace/cxx-cmake-app/commit/a53424d721dadce66cce1f831e94fdd05711b3df)), closes [#6](https://github.com/SherlockInSpace/cxx-cmake-app/issues/6)
