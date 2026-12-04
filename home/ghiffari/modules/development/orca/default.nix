{ pkgs, ... }:

let
  orca = pkgs.callPackage ./package.nix { };
in
{
  home.packages = [ orca ];
}
