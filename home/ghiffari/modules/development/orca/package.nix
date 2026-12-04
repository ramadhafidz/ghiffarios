{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "orca";
  version = "1.4.284";

  src = fetchurl {
    url = "https://github.com/stablyai/orca/releases/download/v${version}/orca-linux.AppImage";
    hash = "sha256-e0TtbawTKoN4SRVmOP2pJtt0uU6gFL2kaATHsYGDmiA=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    if [ -f "${appimageContents}/orca-ide.desktop" ]; then
      install -Dm644 "${appimageContents}/orca-ide.desktop" "$out/share/applications/${pname}.desktop"
      substituteInPlace "$out/share/applications/${pname}.desktop" \
        --replace-fail "Exec=AppRun" "Exec=${pname}" \
        --replace-fail "Icon=orca-ide" "Icon=$out/share/pixmaps/${pname}.png"
    fi
    if [ -f "${appimageContents}/usr/share/icons/hicolor/512x512/apps/orca-ide.png" ]; then
      install -Dm644 "${appimageContents}/usr/share/icons/hicolor/512x512/apps/orca-ide.png" "$out/share/icons/hicolor/512x512/apps/${pname}.png"
      install -Dm644 "${appimageContents}/usr/share/icons/hicolor/512x512/apps/orca-ide.png" "$out/share/pixmaps/${pname}.png"
    fi
  '';

  meta = {
    description = "Next-gen IDE for parallel agentic development";
    homepage = "https://github.com/stablyai/orca";
    changelog = "https://github.com/stablyai/orca/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "orca";
    platforms = [ "x86_64-linux" ];
  };
}
