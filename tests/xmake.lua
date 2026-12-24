-- Add Google Test package
add_requires("gtest v1.18.0", {configs = {main = true, gmock = true}})

-- Add test target
target("example-cxx-xmake-tests")
    set_targetdir("$(builddir)/bin")
    set_kind("binary")
    add_files("*.cpp")
    add_deps("example_cxx_xmake_lib")
    add_packages("gtest")
    add_links("gtest_main")

    if is_plat("windows") then
        -- fixes "LINK : fatal error LNK1561: entry point must be defined"
        add_ldflags("/subsystem:console")
    end
