{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  installShellFiles,
  makeBinaryWrapper,
  zstd,
  ripgrep,
  bubblewrap,
  versionCheckHook,
  writableTmpDirAsHomeHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "codex";
  version = "0.177.4";

  src = fetchurl {
    url = "https://github.com/openai/codex/releases/download/rust-v${finalAttrs.version}/codex-package-x86_64-unknown-linux-musl.tar.zst";
    hash = "sha256-2ufKR/nNKDXE5tfI+E2Pnc82M7Ti9V93KXxA13CM1ls=";
  };

  sourceRoot = ".";
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    installShellFiles
    makeBinaryWrapper
    zstd
  ];

  strictDeps = true;

  unpackPhase = ''
    runHook preUnpack
    tar --use-compress-program=unzstd -xf "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    cp -a bin codex-package.json codex-path codex-resources "$out/"
    chmod +x "$out/bin/codex" "$out/bin/codex-code-mode-host" "$out/bin/codex-exec-server"
    chmod +x "$out/codex-path/rg" "$out/codex-resources/bwrap" "$out/codex-resources/voice/bin/codex-voice-host"

    addAutoPatchelfSearchPath "$out/codex-resources/voice/lib"

    wrapProgram "$out/bin/codex" \
      --prefix PATH : ${lib.makeBinPath [ ripgrep bubblewrap ]}

    installShellCompletion --cmd codex \
      --bash <("$out/bin/codex" completion bash) \
      --fish <("$out/bin/codex" completion fish) \
      --zsh <("$out/bin/codex" completion zsh)

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [
    writableTmpDirAsHomeHook
    versionCheckHook
  ];
  versionCheckProgramArg = "--version";

  meta = {
    description = "Lightweight coding agent that runs in your terminal";
    homepage = "https://github.com/openai/codex";
    changelog = "https://raw.githubusercontent.com/openai/codex/refs/tags/rust-v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "codex";
  };
})
