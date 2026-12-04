{ pkgs, ... }:

let
  mkNerdFontZip =
    {
      name,
      zipName,
      hash,
    }:
    pkgs.stdenvNoCC.mkDerivation {
      pname = "nerd-fonts-${name}";
      version = "3.5.1";
      src = pkgs.fetchzip {
        url = "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/${zipName}.zip";
        inherit hash;
        stripRoot = false;
      };
      installPhase = ''
        runHook preInstall
        install -m444 -D -t $out/share/fonts/truetype *.ttf 2>/dev/null || true
        install -m444 -D -t $out/share/fonts/opentype *.otf 2>/dev/null || true
        runHook postInstall
      '';
    };

  openDyslexicNerdFont = mkNerdFontZip {
    name = "opendyslexic";
    zipName = "OpenDyslexic";
    hash = "sha256-+rJINvHMfpsWgw/SvWwkIX8PkhqdkdK325+vy2ErtV0=";
  };
  hermitNerdFont = mkNerdFontZip {
    name = "hermit";
    zipName = "Hermit";
    hash = "sha256-jDzb9dX47ceuWKv14UTgfeX0C2fHBJ3r/2oXlz6Bfpo=";
  };
  agaveNerdFont = mkNerdFontZip {
    name = "agave";
    zipName = "Agave";
    hash = "sha256-PVQuwcE31yCjBS6vhl9KSBg2pNl3rbFj7XI8+CKvesk=";
  };
  firaCodeNerdFont = mkNerdFontZip {
    name = "fira-code";
    zipName = "FiraCode";
    hash = "sha256-TR53vd5/usNJtdLhzMJWKCiEWRJQATYYpa0bFY6Gsdk=";
  };

  bebasNeueFont = pkgs.stdenvNoCC.mkDerivation {
    pname = "bebas-neue";
    version = "2.000-unstable-2020-02-19";
    src = pkgs.fetchFromGitHub {
      owner = "dharmatype";
      repo = "Bebas-Neue";
      rev = "46e72cec95ee599f72c0de4a12cfe64828949236";
      hash = "sha256-dtllW1h2yxklwh7dztWeMbIfBGWllMt15S1fZO1YJUs=";
    };
    installPhase = ''
      runHook preInstall
      install -m444 -D -t $out/share/fonts/truetype "fonts/BebasNeue(2014)ByFontFabric/"*.ttf
      runHook postInstall
    '';
    meta = {
      description = "Bebas Neue display font family";
      homepage = "https://github.com/dharmatype/Bebas-Neue";
      license = pkgs.lib.licenses.ofl;
      platforms = pkgs.lib.platforms.all;
    };
  };

  zenTokyoZooFont = pkgs.stdenvNoCC.mkDerivation {
    pname = "zen-tokyo-zoo";
    version = "1.000-unstable-2021-07-02";
    src = pkgs.fetchFromGitHub {
      owner = "googlefonts";
      repo = "zen-tokyo-zoo";
      rev = "083c7b58656f53568f964d72b31bba42b3df28c2";
      hash = "sha256-vwwkr4XJRQojseP6x1c9a3N1V31FEhtFvwRAHyAKQac=";
    };
    installPhase = ''
      runHook preInstall
      install -m444 -D -t $out/share/fonts/truetype fonts/ttf/*.ttf
      runHook postInstall
    '';
    meta = {
      description = "Zen Tokyo Zoo display font";
      homepage = "https://github.com/googlefonts/zen-tokyo-zoo";
      license = pkgs.lib.licenses.ofl;
      platforms = pkgs.lib.platforms.all;
    };
  };
in
{
  home.packages = with pkgs; [
    # Nerd Fonts
    nerd-fonts.jetbrains-mono
    openDyslexicNerdFont
    hermitNerdFont
    agaveNerdFont
    firaCodeNerdFont

    # General & design font families
    open-dyslexic
    corefonts
    roboto
    vista-fonts
    plus-jakarta-sans
    montserrat
    poppins
    bebasNeueFont
    zenTokyoZooFont
  ];
}
