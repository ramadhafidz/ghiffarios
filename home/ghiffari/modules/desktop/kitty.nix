{ lib, pkgs, ... }:

{
  stylix.targets.kitty.enable = false;

  programs.kitty = {
    enable = true;
    font = {
      name = "Hurmit Nerd Font Mono";
      size = 10;
    };
    settings = {
      enable_audio_bell = false;
      confirm_os_window_close = 0;
      window_padding_width = 8;
      background_opacity = "0.0";
      background_blur = 1;
      dynamic_background_opacity = true;
      scrollback_lines = 10000;

      # Moonfly color scheme (bluz71/vim-moonfly-colors)
      background = "#080808";
      foreground = "#bdbdbd";
      cursor = "#8e8e8e";
      selection_background = "#b2ceee";
      selection_foreground = "#080808";

      # Normal colors
      color0 = "#323437";
      color1 = "#ff5d5d";
      color2 = "#8cc85f";
      color3 = "#e3c78a";
      color4 = "#80a0ff";
      color5 = "#cf87e8";
      color6 = "#79dac8";
      color7 = "#c6c6c6";

      # Bright colors
      color8 = "#949494";
      color9 = "#ff5189";
      color10 = "#36c692";
      color11 = "#c6c684";
      color12 = "#74b2ff";
      color13 = "#ae81ff";
      color14 = "#85dc85";
      color15 = "#e4e4e4";
    };
  };

  home.activation.kdeDefaultTerminal = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 \
      --file "$HOME/.config/kdeglobals" \
      --group General \
      --key TerminalApplication \
      kitty
  '';
}
