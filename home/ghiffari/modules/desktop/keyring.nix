{ lib, pkgs, ... }:

let
  kwriteconfig = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";
in
{
  # Stop KDE's ksecretd from claiming org.freedesktop.secrets in Plasma so
  # gnome-keyring-daemon serves Secret Service across both Plasma and Niri.
  home.activation.configureKeyring = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD ${kwriteconfig} \
      --file "$HOME/.config/kwalletrc" \
      --group org.freedesktop.secrets \
      --key apiEnabled \
      --type bool false
  '';
}
