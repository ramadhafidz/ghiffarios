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
        ./zen-browser
        ./obs.nix
        ./ssh.nix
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
