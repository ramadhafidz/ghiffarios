{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "openbot";
  version = "0.80.0";

  src = fetchurl {
    url = "https://github.com/nightly-labs/openbot/releases/download/v${version}/OpenBot-${version}-x86_64.AppImage";
    hash = "sha256-DngVvnPznSSOLdn5YX5AhwEFru/iQaj+9P65ALksKUQ=";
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
        --replace-fail "Exec=AppRun" "Exec=${pname}"
    fi
    if [ -d "${appimageContents}/usr/share/icons" ]; then
      cp -r "${appimageContents}/usr/share/icons" "$out/share/"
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
