{ lib, pkgs, ... }:

let
    # Force Chromium/Electron apps to use gnome-libsecret in both Plasma and Niri
    # instead of switching between kwallet6 (Plasma) and libsecret (Niri).
    withPasswordStore = pkg: bins:
        pkgs.symlinkJoin {
            name = "${pkg.pname or pkg.name}-libsecret";
            paths = [ pkg ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
                for f in $out/share/applications/*.desktop; do
                    if [ -L "$f" ]; then
                        cp --remove-destination "$(readlink -f "$f")" "$f"
                        substituteInPlace "$f" --replace-quiet "${pkg}/bin/" "$out/bin/"
                    fi
                done
            '' + lib.concatMapStringsSep "\n" (bin: ''
                wrapProgram "$out/bin/${bin}" \
                    --add-flags "--password-store=gnome-libsecret"
            '') bins;
            meta = pkg.meta or { };
        };
in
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
        (withPasswordStore brave [ "brave" ])
        (withPasswordStore discord [ "discord" "Discord" ])
        (withPasswordStore vesktop [ "vesktop" ])
        telegram-desktop
        (withPasswordStore vscodium [ "codium" ])
        pear-desktop
        scrcpy
        android-tools
        gpu-screen-recorder-gtk
        unrar
        p7zip
        thunar
        sigil
        pandoc
        poppler-utils
    ];
}
