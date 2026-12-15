{ pkgs, ... }:

let
  opencode-hop = pkgs.callPackage ./package.nix { };
in
{
  home.packages = [
    opencode-hop
  ];
}
