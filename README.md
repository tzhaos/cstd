# cstd

[![CI](https://github.com/tzhaos/cstd/actions/workflows/ci.yml/badge.svg)](https://github.com/tzhaos/cstd/actions/workflows/ci.yml)
[![C++23](https://img.shields.io/badge/C%2B%2B-23%20Modules-00599C.svg)](https://en.cppreference.com/w/cpp/23)
[![Platforms](https://img.shields.io/badge/Platforms-Windows%20x64%20%7C%20Android%2015%2016KB-2563EB.svg)](#requirements)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**English** | [简体中文](README.zh-CN.md)

Shared C++23 `import std;` module toolchain bridge for Windows (MSVC) and Android (NDK r30 LTS / libc++ with 16 KB ELF page alignment).

---

## C++23 Stack Overview

| Layer | Repository | Module / Target | Role |
| :---: | :--- | :--- | :--- |
| **L0** | **[cstd](https://github.com/tzhaos/cstd)** | `std` (`cstd_android`) | Cross-platform C++23 `import std;` toolchain glue |
| **L1** | [cbase](https://github.com/tzhaos/cbase) | `cbase` | Headless OS, crypto, HTTP, ZIP, updater, tray & installer foundation |
| **L2** | [cgui](https://github.com/tzhaos/cgui) | `cgui` | GPU-accelerated C++23 UI rendering & Yoga Flexbox engine |
| **L3** | [cgui_kit](https://github.com/tzhaos/cgui_kit) | `cgui.kit` (`cgui_kit`) | Cross-platform UI widgets, themes, virtualized tables & charts |
| **L4** | [cproxy](https://github.com/tzhaos/cproxy) | `cproxy` | Pure C++23 proxy, routing, GeoIP/GeoSite, FakeIP DNS & lwIP TUN kernel |
| **L5** | [cclash](https://github.com/tzhaos/cclash) | `cclash.*` | Native Windows & Android proxy client |

---

## Key Capabilities

- **Unified C++23 Module Setup (`cstd_setup_cxx23_modules`)**: Configures C++23 language mode, UTF-8 source/execution encoding, MSVC `/permissive-`, Android 16 KB `PT_LOAD` alignment (`-z max-page-size=16384 -z common-page-size=16384`), and centralized Android Bionic module compatibility defines (`-U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0 -D__BIONIC_CTYPE_INLINE=inline`).
- **Deterministic `import std;` Across Toolchains (`cstd_add_std_module_dep`)**: Uses MSVC's built-in `std` module on Windows and attaches the compiled `cstd_android` static module target (`src/std.cppm`) on Android.
- **Pinned NDK Verification**: Validates Android NDK revision (`30.0.16248370`) and `src/std.cppm` SHA-256 at configure time to guarantee reproducible BMI generation.

---

## Repository Layout

```text
cstd/
├── src/
│   └── std.cppm                 # Pinned libc++ std module source for Android NDK
├── tests/
│   ├── cstd_smoke.ixx           # C++23 named module smoke test
│   └── main.cpp                 # Smoke binary entrypoint
├── xmake/
│   └── cstd_target.lua          # Reusable downstream Xmake integration script
└── xmake.lua
```

---

## Requirements

- **Windows**: Windows 10 / 11 (x64), Visual Studio 2022+ (MSVC v143+ with C++23 Modules)
- **Android**: Android NDK `30.0.16248370` (API 26+, `c++_static`, `arm64-v8a` / `x86_64`)
- **Build System**: [Xmake](https://xmake.io) 3.0.0+

---

## Build & Test

### Windows x64

```powershell
$env:XMAKE_CONFIGDIR = ".xmake-win64"
xmake f -p windows -a x64 -m release -y
xmake build cstd_smoke
xmake build cstd_smoke_bin
xmake run cstd_smoke_bin
```

### Android `arm64-v8a`

```powershell
$env:XMAKE_CONFIGDIR = ".xmake-android-arm64-v8a"
xmake f -p android -a arm64-v8a -m release --ndk="F:\Android\Sdk\ndk\30.0.16248370" --ndk_sdkver=26 --runtimes=c++_static --ndk_cxxstl=c++_static -y
xmake build cstd_smoke
xmake build cstd_smoke_bin
```

---

## Downstream Integration

Place `cstd` as a sibling directory (`../cstd`) and include `xmake/cstd_target.lua`:

```lua
includes("../cstd/xmake/cstd_target.lua")
cstd_setup_cxx23_modules()

target("my_module_lib")
    set_kind("static")
    cstd_add_std_module_dep()
    add_files("src/my_module.ixx", {public = true})
```

```cpp
export module my_module_lib;
import std;

export int add(int a, int b) { return a + b; }
```

---

## License

Released under the [MIT License](LICENSE).
