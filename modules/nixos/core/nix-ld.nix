{ pkgs, ... }:

{
    # Dynamic linker for prebuilt Python/CUDA wheels and external binaries (e.g. uv, PyTorch, Unity tools)
    programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
            stdenv.cc.cc
            zlib
            glib
            libglvnd
            libtinfo
        ];
    };
}
