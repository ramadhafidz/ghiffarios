{ pkgs, ... }:

{
    users.users.ghiffari = {
        isNormalUser = true;
        description = "Hafidz Ramadhan Ghiffari";
        extraGroups = [
            "gamemode"
            "networkmanager"
            "wheel"
        ];
        shell = pkgs.zsh;
    };
}
