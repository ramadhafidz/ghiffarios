{ pkgs, ... }:

let
  t3code = pkgs.callPackage ./package.nix { };
in
{
  home.packages = [ t3code ];

  # Handles the t3code:// and t3code-dev:// links used by T3 Connect pairing.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/t3code" = "t3code.desktop";
      "x-scheme-handler/t3code-dev" = "t3code.desktop";
    };
  };
}
