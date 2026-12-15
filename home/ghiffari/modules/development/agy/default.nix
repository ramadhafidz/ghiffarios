{ pkgs, ... }:

{
  home.packages = [
    (pkgs.callPackage ./package.nix { })
    pkgs.wl-clipboard
  ];
}
