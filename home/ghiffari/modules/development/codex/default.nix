{ pkgs, ... }:

let
  codex = pkgs.callPackage ./package.nix { };
in
{
  home.packages = [ codex ];
}
