{ lib, pkgs, ... }:

let
  themeId = "org.ghiffari.klassydarkwhitesur.desktop";
  kwriteconfig = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";

  metadataJson = builtins.toJSON {
    KPackageStructure = "Plasma/LookAndFeel";
    KPlugin = {
      Authors = [
        {
          Name = "Ghiffari";
        }
      ];
      Category = "";
      Description = "Custom Global Theme: Klassy Dark colors, Klassy style & window decoration (Circle, Ark), and WhiteSur-dark Plasma style";
      Id = themeId;
      License = "GPL-3.0";
      Name = "Klassy Dark WhiteSur";
    };
    "X-Plasma-APIVersion" = "2";
  };

  defaultsIni = ''
    [kdeglobals][General]
    ColorScheme=KlassyDark

    [kdeglobals][KDE]
    widgetStyle=Klassy

    [kwinrc][org.kde.kdecoration2]
    library=org.kde.klassy
    theme=Klassy

    [plasmarc][Theme]
    name=WhiteSur-dark
  '';
in
{
  xdg.dataFile = {
    "plasma/look-and-feel/${themeId}/metadata.json" = {
      force = true;
      text = metadataJson;
    };
    "plasma/look-and-feel/${themeId}/contents/defaults" = {
      force = true;
      text = defaultsIni;
    };
  };

  home.activation.configureGlobalTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    KDEGLOBALS="$HOME/.config/kdeglobals"
    PLASMARC="$HOME/.config/plasmarc"
    KWINRC="$HOME/.config/kwinrc"
    KLASSYRC="$HOME/.config/klassy/klassyrc"

    $DRY_RUN_CMD ${kwriteconfig} --file "$KDEGLOBALS" --group General --key ColorScheme KlassyDark
    $DRY_RUN_CMD ${kwriteconfig} --file "$KDEGLOBALS" --group KDE --key LookAndFeelPackage "${themeId}"
    $DRY_RUN_CMD ${kwriteconfig} --file "$KDEGLOBALS" --group KDE --key widgetStyle Klassy

    $DRY_RUN_CMD ${kwriteconfig} --file "$PLASMARC" --group Theme --key name WhiteSur-dark

    $DRY_RUN_CMD ${kwriteconfig} --file "$KWINRC" --group org.kde.kdecoration2 --key library org.kde.klassy
    $DRY_RUN_CMD ${kwriteconfig} --file "$KWINRC" --group org.kde.kdecoration2 --key theme Klassy

    $DRY_RUN_CMD ${kwriteconfig} --file "$KLASSYRC" --group Windeco --key ButtonShape ShapeSmallCircle
    $DRY_RUN_CMD ${kwriteconfig} --file "$KLASSYRC" --group Windeco --key ButtonIconStyle StyleArk
  '';
}
