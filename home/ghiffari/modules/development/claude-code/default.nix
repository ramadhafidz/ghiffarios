{ lib, pkgs, ... }:

{
  home.packages = [
    (pkgs.claude-code.override {
      manifest = lib.importJSON ./manifest.json;
    })
  ];

  programs.zsh.shellAliases = {
    claude-code = "claude";
  };
}
