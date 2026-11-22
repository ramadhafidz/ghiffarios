{ pkgs, ... }:

{
    imports = [
        ./mpv.nix
        ./arrpc.nix
        ./artcraft.nix
        ./ani-cli-rs
        ./wibu-cli
        ./harv
        ./lichii
    ];

    home.packages = with pkgs; [
        brave
        discord
        vesktop
        telegram-desktop
        vscodium
        gpu-screen-recorder-gtk
        unrar
        p7zip
    ];
}
