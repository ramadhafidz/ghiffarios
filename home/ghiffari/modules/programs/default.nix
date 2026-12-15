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

    # Discord 1.0.159 (nixos-26.05) hardcodes OpenH264 2.5.1 in app.asar while
    # MediaEngineStore only keeps 2.7.0, so H.264 streams/cameras fail with
    # Error 2012 (avcodec_open2 error -1313558101, "Failed to initialize decoder").
    # Both filenames have the same length, so renaming in place keeps asar
    # offsets intact. Upstream nixpkgs fixed this in #581099 for newer layouts.
    discordPatched = pkgs.discord.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
            for f in "$out/opt/Discord/resources/app.asar" \
                     "$out/opt/Discord/modules/discord_desktop_core/core.asar"; do
                if [ -f "$f" ] && grep -qF 'libopenh264-2.5.1-linux64.7.so' "$f"; then
                    chmod u+w "$f"
                    sed -i 's/libopenh264-2\.5\.1-linux64\.7\.so/libopenh264-2\.7\.0-linux64\.8\.so/g' "$f"
                fi
            done
        '';
    });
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
        (withPasswordStore discordPatched [ "discord" "Discord" ])
        (withPasswordStore vesktop [ "vesktop" ])
        telegram-desktop
        qbittorrent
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
