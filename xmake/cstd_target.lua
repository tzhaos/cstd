local kCstdRoot = path.absolute(path.directory(os.scriptdir()))
local kExpectedNdkRevision = "30.0.16248370"
local kExpectedStdCppmSha256 = "9E81D3A9C980F0F891A9B14C29FBF4597A8FD5E3723F02E67529922C0A664955"

function cstd_setup_cxx23_modules()
    set_languages("c++23")
    set_encodings("utf-8")
    set_policy("build.c++.modules", true)
    if is_plat("windows") then
        set_policy("build.c++.modules.std", true)
    elseif is_plat("android") then
        -- Centralize Android Bionic module-compat flags so downstream .ixx files
        -- can `import std;` cleanly alongside NDK headers without per-file #define hacks.
        add_cxflags("-fPIC", "-U_FORTIFY_SOURCE", "-D_FORTIFY_SOURCE=0", "-D__BIONIC_CTYPE_INLINE=inline")
        add_ldflags("-Wl,-z,max-page-size=16384", {force = true})
        add_shflags("-Wl,-z,max-page-size=16384", {force = true})
        set_policy("build.c++.modules.std", false)
    end
end

function cstd_add_std_module_dep()
    if is_plat("android") then
        add_deps("cstd_android", {public = true})
    end
end

if is_plat("android") then
    local std_cppm_path = path.join(kCstdRoot, "src", "std.cppm")
    local std_src_dir = path.join(kCstdRoot, "src")

    target("cstd_android")
        set_group("libs")
        set_kind("static")
        set_languages("c++23")
        set_encodings("utf-8")
        add_cxflags("-fPIC")
        add_cxflags("-U_FORTIFY_SOURCE", "-D_FORTIFY_SOURCE=0", "-D__BIONIC_CTYPE_INLINE=inline", {public = true})
        set_policy("build.c++.modules", true)
        set_policy("build.c++.modules.std", false)

        on_config(function (target)
            local ndk = get_config("ndk") or os.getenv("ANDROID_NDK_HOME")
            assert(ndk and os.isdir(ndk),
                "Android NDK path not found (pass --ndk=... or set ANDROID_NDK_HOME)")

            local props_path = path.join(ndk, "source.properties")
            assert(os.isfile(props_path), "NDK source.properties missing: " .. props_path)
            local props = io.readfile(props_path)
            local rev = props:match("Pkg%.Revision%s*=%s*([^\r\n]+)")
            if rev then
                rev = rev:trim()
            end
            assert(rev == kExpectedNdkRevision,
                string.format(
                    "NDK Version Guard failed: expected Pkg.Revision=%s, got=%s (std.cppm is pinned to NDK r30 LTS LLVM commit 2d287f51)",
                    kExpectedNdkRevision, tostring(rev)))

            assert(os.isfile(std_cppm_path), "std.cppm missing: " .. std_cppm_path)
            local actual_sha = hash.sha256(std_cppm_path)
            assert(actual_sha and actual_sha:upper() == kExpectedStdCppmSha256,
                string.format(
                    "std.cppm SHA-256 Guard failed: expected=%s, got=%s (%s)",
                    kExpectedStdCppmSha256, tostring(actual_sha), std_cppm_path))

            cprint("${green}[cstd] Verified NDK=%s, std.cppm SHA-256 OK${clear}", rev)
        end)

        add_files(std_cppm_path, {public = true})
        add_includedirs(std_src_dir, {public = true})
end
