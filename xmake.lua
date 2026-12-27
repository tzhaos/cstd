set_project("cstd")
set_version("0.1.0")
set_xmakever("3.0.0")

add_rules("mode.release", "mode.debug")

includes("xmake/cstd_target.lua")
cstd_setup_cxx23_modules()

if is_plat("windows") then
    add_cxxflags("/W4", "/permissive-", "/Zc:__cplusplus", {tools = {"cl"}})
else
    add_cxxflags("-Wall", "-Wextra")
end

target("cstd_smoke_mod")
    set_kind("static")
    cstd_add_std_module_dep()
    add_files("tests/cstd_smoke.ixx", {public = true})

target("cstd_smoke")
    set_kind("shared")
    add_deps("cstd_smoke_mod")
    add_files("tests/capi.cpp")

target("cstd_smoke_bin")
    set_kind("binary")
    add_deps("cstd_smoke_mod")
    add_files("tests/main.cpp")
