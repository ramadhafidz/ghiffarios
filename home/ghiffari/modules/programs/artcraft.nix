{ pkgs, lib, ... }:

let
  mkCraftApp =
    {
      pname,
      version,
      sha256,
      repoName ? pname,
      binName ? pname,
      description,
    }:
    pkgs.stdenvNoCC.mkDerivation rec {
      inherit pname version;

      src = pkgs.fetchurl {
        url = "https://github.com/storytold/${repoName}/releases/download/v${version}/${pname}-${version}-linux-x86_64.tar.gz";
        inherit sha256;
      };

      nativeBuildInputs = [
        pkgs.autoPatchelfHook
        pkgs.makeWrapper
      ];

      buildInputs = with pkgs; [
        stdenv.cc.cc.lib
        libGL
        vulkan-loader
        libxkbcommon
        wayland
        libx11
        libxcursor
        libxi
        libxrandr
        alsa-lib
        dbus
      ];

      sourceRoot = ".";

      installPhase = ''
        runHook preInstall

        cd *-linux-x86_64
        mkdir -p $out
        cp -r bin share $out/

        runHook postInstall
      '';

      postFixup = ''
        for bin in $out/bin/*; do
          if [ -f "$bin" ] && [ -x "$bin" ]; then
            wrapProgram "$bin" \
              --prefix LD_LIBRARY_PATH : "/run/opengl-driver/lib:${lib.makeLibraryPath buildInputs}"
          fi
        done
      '';

      meta = {
        inherit description;
        homepage = "https://getartcraft.com";
        license = lib.licenses.asl20;
        platforms = [ "x86_64-linux" ];
        mainProgram = binName;
      };
    };

  artcraftLauncher = mkCraftApp {
    pname = "artcraft-launcher";
    repoName = "craft-launcher";
    version = "0.20.4";
    sha256 = "b647764a514b9f3bb7eccd6db3938534e9a293a044df086935261d765143aa65";
    description = "Official ArtCraft Launcher & updater for the Craft app suite";
  };

  photocraft = mkCraftApp {
    pname = "photocraft";
    version = "0.23.1";
    sha256 = "4383aef67a07cc370ad250a6ed60015205d3e6c463faf3ff4b0f67b8178ccfc8";
    description = "Raster photo and image editor (Photoshop alternative)";
  };

  vectorcraft = mkCraftApp {
    pname = "vectorcraft";
    version = "0.24.1";
    sha256 = "a090514252fde145495ac6fc65d6ff1311d698998e57ba434d5d0896c3d1fbfa";
    description = "Vector graphics and illustration editor (Illustrator alternative)";
  };

  lightcraft = mkCraftApp {
    pname = "lightcraft";
    version = "0.22.0";
    sha256 = "103b3178047be768d29f88616308604a3474c305575bd42f922103939f15246c";
    description = "RAW photo development and color grading editor (Lightroom alternative)";
  };

  effectcraft = mkCraftApp {
    pname = "effectcraft";
    version = "0.25.1";
    sha256 = "6f29ff7e0359909fe1dbf6fd3cfd8430a0362349b612c5eb2cfc8fee7b9e2760";
    description = "Motion graphics and visual effects compositing (After Effects alternative)";
  };

  wordcraft = mkCraftApp {
    pname = "wordcraft";
    version = "0.19.1";
    sha256 = "ec8d8cc2b9204ac03d1380cec910defdf2e8850d93e9b87d6184eafef61968b4";
    description = "Document layout and rich text editor (Word alternative)";
  };

  gridcraft = mkCraftApp {
    pname = "gridcraft";
    version = "0.19.1";
    sha256 = "8d97bba2d5bb00fd69ed55064852c1fd914de40d5ecd55ca01c8df81b828946d";
    description = "Spreadsheet and data table calculation editor (Excel alternative)";
  };

  craftAnything = mkCraftApp {
    pname = "craft-anything";
    version = "0.6.1";
    sha256 = "83ec0730c9117f399122b315c63ed4c3a8d31ac55bddd74cb8b33cd2f76ef704";
    description = "AI Agentic software and game prototyping & reverse-engineering tool";
  };

  figcraft = mkCraftApp {
    pname = "figcraft";
    version = "0.18.1";
    sha256 = "8276d2ac55c6f77f7af3a411a9b00415d3feb0b59607a54523311340e653fc19";
    description = "UI/UX design and prototyping editor (Figma alternative)";
  };

  filmcraft = mkCraftApp {
    pname = "filmcraft";
    version = "0.20.1";
    sha256 = "3e4fea3cb8d473e68f189a0a8792ba46160fab507adab3ab8920073fd41f24fa";
    description = "Non-linear video editor (Premiere Pro / DaVinci Resolve alternative)";
  };
in
{
  home.packages = [
    artcraftLauncher
    photocraft
    vectorcraft
    lightcraft
    effectcraft
    wordcraft
    gridcraft
    craftAnything
    figcraft
    filmcraft
  ];
}
