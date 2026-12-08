{ pkgs, ... }:

let
  openbotRaw = pkgs.callPackage ./package.nix { };

  # Point OpenBot's built-in Antigravity ACP provider to the Nix-managed `agy` CLI
  # so it doesn't try to download an unpatched upstream binary on NixOS.
  openbot = pkgs.symlinkJoin {
    name = "openbot-${openbotRaw.version}";
    paths = [ openbotRaw ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/openbot \
        --set OPENBOT_ANTIGRAVITY_PATH "/etc/profiles/per-user/ghiffari/bin/agy" \
        --add-flags "--password-store=gnome-libsecret"
    '';
    meta = openbotRaw.meta;
  };
in

{
  home.packages = [ openbot ];
}
