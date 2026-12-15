{
  lib,
  fetchurl,
  appimageTools,
  makeWrapper,
}:

let
  pname = "t3code";
  version = "0.1.15";

  # Upstream only publishes AppImage/.deb/tarballs (no source release that can be
  # built against nixos-26.05 without a second nixpkgs). Wrap the official AppImage.
  src = fetchurl {
    url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/T3-Code-x86_64.AppImage";
    hash = "sha256-rgdPSRFqAxLxQnS77RQONukf0ftNP/aHlZcP6cJzM6k=";
  };

  appimageContents = appimageTools.extractType2 { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands = ''
    install -Dm 644 ${appimageContents}/t3code.desktop -t $out/share/applications
    substituteInPlace $out/share/applications/t3code.desktop \
      --replace-fail "Exec=AppRun %U" "Exec=$out/bin/t3code %U"

    install -Dm 644 ${appimageContents}/usr/share/icons/hicolor/512x512/apps/t3code.png \
      -t $out/share/icons/hicolor/512x512/apps

    wrapProgram $out/bin/${pname} \
      --add-flags "--ozone-platform-hint=auto" \
      --add-flags "--enable-features=WaylandWindowDecorations"
  '';

  meta = {
    description = "Open-source control plane for coding agents (Claude Code, Codex, OpenCode, and more)";
    homepage = "https://t3.codes";
    changelog = "https://github.com/pingdotgg/t3code/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
