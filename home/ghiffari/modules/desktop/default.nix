{ pkgs, ... }:

{
  stylix.targets.qt.enable = false;
  stylix.targets.kde.enable = false;
  gtk.gtk2.force = true;
  gtk.iconTheme.name = "Mkos-Big-Sur-Night";

  imports = [
    ./konsole.nix
    ./kitty.nix
    ./blur.nix
    ./animations.nix
    ./global-theme.nix
    ./dock.nix
    ./fonts.nix
    ./quickshell.nix
    ./hyprland.nix
  ];

  home.packages = with pkgs; [
    latte-dock-ng
    wl-clipboard
    kdePackages.kate
  ];
}
