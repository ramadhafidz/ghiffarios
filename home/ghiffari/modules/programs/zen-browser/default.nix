{ pkgs, ... }:

let
  zenUnwrapped = pkgs.callPackage ./package.nix { };
  zenBrowser = (pkgs.wrapFirefox.override { ffmpeg_7 = pkgs.ffmpeg_8; }) zenUnwrapped {
    pname = "zen-browser";
    version = zenUnwrapped.version;
    wmClass = "zen";
  };
in
{
  home.packages = [ zenBrowser ];
}
