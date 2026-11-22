{ pkgs, ... }:

let
  ani-cli-rs = pkgs.callPackage ./package.nix { };
in

{
  home.packages = [ ani-cli-rs ];

  # ani-cli-rs passes each provider subtitle track to mpv as an external
  # `--sub-file`, so mpv cannot infer a language and pins the provider's
  # default track (usually English). This script re-selects the Indonesian
  # track after load, matching provider filenames such as `ind-27.vtt`.
  home.file.".config/mpv/scripts/ani-cli-rs-indonesian-subs.lua".source =
    ./indonesian-subs.lua;
}
