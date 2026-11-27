{ pkgs, ... }:

let
  openbot = pkgs.callPackage ./package.nix { };
in

{
  home.packages = [ openbot ];
}
