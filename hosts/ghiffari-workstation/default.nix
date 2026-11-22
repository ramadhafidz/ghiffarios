{ pkgs, inputs, lib, ... }:

{
    imports = [
        ./hardware-configuration.nix

        ../../modules/nixos/core
        ../../modules/nixos/networking
        ../../modules/nixos/desktop
        ../../modules/nixos/security
        ../../modules/nixos/services
        ../../modules/nixos/users/ghiffari.nix
        ../../modules/nixos/users/muse.nix
        ../../modules/nixos/users/shell.nix

        ../../modules/gaming/system-libs.nix
        ../../modules/gaming/system.nix
        ./hardware/nvidia.nix
        ./hardware/intel-fallback.nix
        ./hardware/udev.nix
        ./hardware/bluetooth.nix
        ./hardware/controllers.nix
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    networking.hostName = "ghiffari-workstation";

    system.stateVersion = "26.05";
}