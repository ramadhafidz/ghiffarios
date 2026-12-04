{ pkgs, ... }:

{
  home.packages = with pkgs; [
    nodejs_24
    gdb
    rizin
    binwalk
    yara
    wabt
    file
    patchelf
    upx
    unzip
    xxd
  ];
}
