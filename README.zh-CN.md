# cstd

[![CI](https://github.com/tzhaos/cstd/actions/workflows/ci.yml/badge.svg)](https://github.com/tzhaos/cstd/actions/workflows/ci.yml)
[![C++23](https://img.shields.io/badge/C%2B%2B-23%20Modules-00599C.svg)](https://en.cppreference.com/w/cpp/23)
[![Platforms](https://img.shields.io/badge/Platforms-Windows%20x64%20%7C%20Android%2015%2016KB-2563EB.svg)](#环境要求)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[English](README.md) | **简体中文**

面向 Windows（MSVC）与 Android（NDK r30 LTS / libc++，16 KB ELF 页对齐）的跨平台 C++23 `import std;` 模块工具链桥接层。

---

## C++23 技术栈总览

| 层级 | 仓库 | 模块 / 目标 | 职责 |
| :---: | :--- | :--- | :--- |
| **L0** | **[cstd](https://github.com/tzhaos/cstd)** | `std` (`cstd_android`) | 跨平台 C++23 `import std;` 模块构建配置 |
| **L1** | [cbase](https://github.com/tzhaos/cbase) | `cbase` | 无界面跨平台基础库（文件、加密、HTTP、ZIP、更新、托盘、安装器） |
| **L2** | [cgui](https://github.com/tzhaos/cgui) | `cgui` | GPU 加速 C++23 UI 渲染与 Yoga Flexbox 布局引擎 |
| **L3** | [cgui_kit](https://github.com/tzhaos/cgui_kit) | `cgui.kit` (`cgui_kit`) | 跨平台 UI 组件库、主题系统、虚拟列表与图表 |
| **L4** | [cproxy](https://github.com/tzhaos/cproxy) | `cproxy` | 纯 C++23 代理、分流、GeoIP/GeoSite、FakeIP DNS 与 lwIP TUN 内核 |
| **L5** | [cclash](https://github.com/tzhaos/cclash) | `cclash.*` | Windows 与 Android 原生代理客户端 |

---

## 核心能力

- **统一 C++23 模块配置（`cstd_setup_cxx23_modules`）**：集中配置 C++23 语言标准、UTF-8 编码、MSVC `/permissive-`、Android 16 KB `PT_LOAD` 页对齐（`-z max-page-size=16384 -z common-page-size=16384`）及 Android Bionic 模块兼容宏（`-U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0 -D__BIONIC_CTYPE_INLINE=inline`）。
- **跨工具链 `import std;` 接入（`cstd_add_std_module_dep`）**：Windows 直接使用 MSVC 内置 `std` 模块，Android 自动绑定基于 `src/std.cppm` 编译的 `cstd_android` 静态模块目标。
- **锁定 NDK 基线校验**：配置阶段自动校验 Android NDK 版本（`30.0.16248370`）与 `src/std.cppm` SHA-256，确保跨环境 BMI 产物一致。

---

## 目录结构

```text
cstd/
├── src/
│   └── std.cppm                 # 锁定版本的 Android NDK libc++ std 模块源码
├── tests/
│   ├── cstd_smoke.ixx           # C++23 命名模块冒烟测试
│   └── main.cpp                 # 冒烟测试入口
├── xmake/
│   └── cstd_target.lua          # 下游 Xmake 项目复用脚本
└── xmake.lua
```

---

## 环境要求

- **Windows**：Windows 10 / 11 (x64)，Visual Studio 2022+（支持 C++23 模块的 MSVC v143+）
- **Android**：Android NDK `30.0.16248370`（API 26+，`c++_static`，`arm64-v8a` / `x86_64`）
- **构建工具**：[Xmake](https://xmake.io) 3.0.0+

---

## 编译与测试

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

## 下游集成

将 `cstd` 放在同级目录（`../cstd`），在 `xmake.lua` 中引入 `xmake/cstd_target.lua`：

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

## 开源协议

基于 [MIT License](LICENSE) 发布。
