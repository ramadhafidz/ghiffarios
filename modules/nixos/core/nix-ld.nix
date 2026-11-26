{ pkgs, ... }:

{
    # Dynamic linker for prebuilt Python/CUDA wheels (e.g. uv, PyTorch)
    programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
            stdenv.cc.cc
            zlib
            glib
            libglvnd
        ];
    };
}
