{ pkgs, ... }:

{
    imports = [
        ./mpv.nix
        ./arrpc.nix
        ./artcraft.nix
        ./ani-cli-rs
        ./wibu-cli
        ./lichii
        ./ytmusic-tui
    ];

    home.packages = with pkgs; [
        brave
        discord
        vesktop
        telegram-desktop
        vscodium
        pear-desktop
        scrcpy
        android-tools
        gpu-screen-recorder-gtk
        unrar
        p7zip
        sigil
        pandoc
        poppler-utils
    ];
}
