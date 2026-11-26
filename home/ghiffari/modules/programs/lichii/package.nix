{
  appimageTools,
  fetchurl,
  lib,
  makeWrapper,
  runCommand,
}:

let
  version = "build-366";

  appImage = fetchurl {
    url = "https://github.com/zortos293/Lichii/releases/download/${version}/lichii-linux-x86_64-pgo.AppImage";
    hash = "sha256-sA/HDHFkrqsCMal49avA0UnDY03MH5qzfljw5L06xZg=";
  };

  extracted = appimageTools.extract {
    pname = "lichii";
    inherit version;
    src = appImage;
  };

  wrappedLichii = appimageTools.wrapType2 {
    pname = "lichii-appimage";
    inherit version;
    src = appImage;
  };
in
runCommand "lichii-${version}"
  {
    nativeBuildInputs = [ makeWrapper ];
    meta = {
      description = "Experimental Nintendo Switch and Switch 2 emulator";
      homepage = "https://github.com/zortos293/Lichii";
      license = lib.licenses.gpl3Only;
      mainProgram = "lichii";
      platforms = [ "x86_64-linux" ];
    };
  }
  ''
    mkdir -p "$out/bin"
    makeWrapper ${wrappedLichii}/bin/lichii-appimage "$out/bin/lichii" \
      --set QT_QPA_PLATFORM xcb

    install -Dm644 ${extracted}/usr/share/applications/io.github.zortos293.lichii.desktop \
      "$out/share/applications/io.github.zortos293.lichii.desktop"
    install -Dm644 ${extracted}/usr/share/icons/hicolor/256x256/apps/io.github.zortos293.lichii.png \
      "$out/share/icons/hicolor/256x256/apps/io.github.zortos293.lichii.png"

    # Plasma's icon loader does not resolve the theme name from the user profile,
    # so point the entry at the installed file directly.
    substituteInPlace "$out/share/applications/io.github.zortos293.lichii.desktop" \
      --replace-fail "Icon=io.github.zortos293.lichii" \
      "Icon=$out/share/icons/hicolor/256x256/apps/io.github.zortos293.lichii.png"
  ''
