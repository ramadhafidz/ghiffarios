{ pkgs, ... }:

let
  wibu-cli = pkgs.callPackage ./package.nix { };
in

{
  home.packages = [ wibu-cli ];
}
