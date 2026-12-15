{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "openbot";
  version = "0.89.0";

  src = fetchurl {
    url = "https://github.com/nightly-labs/openbot/releases/download/v${version}/OpenBot-${version}-x86_64.AppImage";
    hash = "sha256-3rS+y7oAtC26PCzOrB2MUWmgIwiYyjVV1m0R63ehBjE=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    if [ -f "${appimageContents}/openbot.desktop" ]; then
      install -Dm644 "${appimageContents}/openbot.desktop" "$out/share/applications/${pname}.desktop"
      substituteInPlace "$out/share/applications/${pname}.desktop" \
        --replace-fail "Exec=AppRun" "Exec=$out/bin/${pname}" \
        --replace-fail "Icon=openbot" "Icon=$out/share/pixmaps/${pname}.png"
    fi
    if [ -f "${appimageContents}/openbot.png" ]; then
      install -Dm644 "${appimageContents}/openbot.png" "$out/share/icons/hicolor/512x512/apps/${pname}.png"
      install -Dm644 "${appimageContents}/openbot.png" "$out/share/pixmaps/${pname}.png"
    fi
  '';

  meta = {
    description = "Local-first desktop workspace for persistent AI teammates";
    homepage = "https://github.com/nightly-labs/openbot";
    changelog = "https://github.com/nightly-labs/openbot/releases/tag/v${version}";
    license = lib.licenses.asl20;
    mainProgram = "openbot";
    platforms = [ "x86_64-linux" ];
  };
}
