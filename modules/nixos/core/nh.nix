{ ... }:

{
  programs.nh = {
    enable = true;
    # Set default flake path so `nh os switch` / `nh os build` works from any directory.
    # Automatic GC remains managed by `nix.gc` in `./default.nix` (mutually exclusive with `nh.clean.enable`).
    flake = "/home/ghiffari/Workspace/personal/ghiffarios";
  };
}
