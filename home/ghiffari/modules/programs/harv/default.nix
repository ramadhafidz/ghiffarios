{ pkgs, ... }:

let
  harv = pkgs.callPackage ./package.nix { };
in

{
  home.packages = [ harv ];
}
