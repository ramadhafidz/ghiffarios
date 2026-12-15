{ pkgs, ... }:

let
  openbotRaw = pkgs.callPackage ./package.nix { };

  # Point OpenBot's built-in Antigravity ACP and Codex providers to the Nix-managed CLIs
  # so it doesn't prefer auto-downloaded binaries over the shared user-profile binaries.
  openbot = pkgs.symlinkJoin {
    name = "openbot-${openbotRaw.version}";
    paths = [ openbotRaw ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/openbot \
        --set OPENBOT_ANTIGRAVITY_PATH "/etc/profiles/per-user/ghiffari/bin/agy" \
        --set OPENBOT_CODEX_PATH "/etc/profiles/per-user/ghiffari/bin/codex" \
        --add-flags "--password-store=gnome-libsecret"
    '';
    meta = openbotRaw.meta;
  };
in

{
  home.packages = [ openbot ];
}
