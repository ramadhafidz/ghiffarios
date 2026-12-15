{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  makeBinaryWrapper,
  wl-clipboard,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "agy";
  version = "1.5.31";
  buildId = "6688508300099584";

  src = fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/${finalAttrs.version}-${finalAttrs.buildId}/linux-x64/cli_linux_x64.tar.gz";
    hash = "sha512-uaxVGNEXqDoueFqdjoL5I6O5D8K6v0EvzpDTdNgmJ6G0DjtUiWQg5wsssuy92SuoPxSxQAylQ9N32hreNDe7mw==";
  };

  sourceRoot = ".";
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeBinaryWrapper
  ];

  strictDeps = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 antigravity $out/bin/agy
    wrapProgram $out/bin/agy \
      --prefix PATH : ${lib.makeBinPath [ wl-clipboard ]}

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];
  versionCheckProgramArg = "--version";

  meta = {
    description = "Google Antigravity CLI";
    homepage = "https://antigravity.google";
    downloadPage = "https://antigravity.google/download";
    changelog = "https://antigravity.google/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "agy";
  };
})
