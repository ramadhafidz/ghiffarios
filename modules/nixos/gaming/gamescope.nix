{ pkgs, ... }:

let
  mkGamescopeProfile = { name, nestedWidth, nestedHeight }:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [ pkgs.gamescope pkgs.gamemode ];
      text = ''
        exec gamescope \
          --backend wayland \
          --output-width 1366 \
          --output-height 768 \
          --nested-width ${toString nestedWidth} \
          --nested-height ${toString nestedHeight} \
          --fullscreen \
          -- gamemoderun "$@"
      '';
    };

  gamescopeNative = mkGamescopeProfile {
    name = "gamescope-game";
    nestedWidth = 1366;
    nestedHeight = 768;
  };

  gamescopeLowVram = mkGamescopeProfile {
    name = "gamescope-game-low-vram";
    nestedWidth = 960;
    nestedHeight = 540;
  };
in

{
  environment.systemPackages = [
    pkgs.gamescope
    gamescopeNative
    gamescopeLowVram
  ];
}
