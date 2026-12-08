{ pkgs, ... }:

let
  betterBlurDx = pkgs.kdePackages.callPackage ./packages/kwin-effects-better-blur-dx.nix { };
in
{
    imports = [
        ./stylix.nix
    ];

    services.xserver.enable = true;

    services.displayManager.sddm.enable = true;
    services.desktopManager.plasma6.enable = true;
    programs.niri.enable = true;
    services.gvfs.enable = true;

    # Dolphin/KIO outside Plasma expects the unprefixed XDG applications.menu.
    # Plasma installs only plasma-applications.menu, so expose it to KService.
    environment.etc."xdg/menus/applications.menu".source = "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

    # Unify Secret portal across Plasma and Niri on gnome-keyring so Electron/Chromium
    # apps share one Secret Service keyring between desktop sessions.
    xdg.portal.config.kde = {
        default = [ "kde" ];
        "org.freedesktop.impl.portal.Settings" = [ "kde" "gtk" ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };

    # Route Niri's screencast interface directly to the GNOME portal backend.
    # programs.niri.enable already adds xdg-desktop-portal-gnome to extraPortals.
    xdg.portal.config.niri."org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];

    environment.systemPackages = with pkgs; [
        klassy
        betterBlurDx
        kde-rounded-corners
    ];

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
        elisa
        khelpcenter
        plasma-browser-integration
        plasma-keyboard
        qtvirtualkeyboard
        kwin-x11
        baloo-widgets
    ];

    services.xserver.xkb = {
        layout = "us";
        variant = "";
    };

    services.printing.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;

    services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
    };
}
