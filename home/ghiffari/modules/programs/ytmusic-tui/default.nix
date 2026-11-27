{ pkgs, ... }:

let
  ytmusic-tui = pkgs.callPackage ./package.nix { };
in

{
  home.packages = [ ytmusic-tui ];
}
