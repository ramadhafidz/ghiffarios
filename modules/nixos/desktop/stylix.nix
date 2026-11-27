{ pkgs, ... }:

{
  stylix = {
    enable = true;
    polarity = "dark";

    # Pure AMOLED Black Base16 palette
    base16Scheme = {
      base00 = "000000"; # Pure AMOLED black background
      base01 = "0a0a0a"; # Lighter background (status bars, panels)
      base02 = "161616"; # Selection background
      base03 = "525252"; # Comments, invisibles
      base04 = "a3a3a3"; # Dark foreground
      base05 = "e5e5e5"; # Default foreground
      base06 = "f5f5f5"; # Light foreground
      base07 = "ffffff"; # Brightest foreground
      base08 = "ff5f5f"; # Red
      base09 = "ff9e64"; # Orange
      base0A = "ffd580"; # Yellow
      base0B = "7ee787"; # Green
      base0C = "79dac8"; # Cyan
      base0D = "7aa2f7"; # Blue
      base0E = "bb9af7"; # Purple
      base0F = "ff7b72"; # Deprecated / embedded
    };

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      sansSerif = {
        package = pkgs.inter;
        name = "Inter";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      sizes = {
        terminal = 10;
        applications = 10;
        desktop = 10;
        popups = 10;
      };
    };

    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };
  };
}
