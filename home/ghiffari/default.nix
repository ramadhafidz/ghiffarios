{ inputs, ... }:

{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
    inputs.niri-dots.homeManagerModules.default

    ./modules/gaming
    ./modules/desktop
    ./modules/programs
    ./modules/programs/zsh.nix
    ./modules/programs/fastfetch.nix
    ./modules/development
  ];

  home.username = "ghiffari";
  home.homeDirectory = "/home/ghiffari";

  home.stateVersion = "26.05";

  niriDots.fullShell.enable = true;

  programs.home-manager.enable = true;
}
