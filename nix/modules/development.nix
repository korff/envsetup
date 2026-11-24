{ pkgs, ... }:
{
    environment.systemPackages = with pkgs; [
        binwalk
        clang
        cmake
        gnumake
        hyperfine
        meson
        ninja
        renderdoc
        zig
    ];
}
