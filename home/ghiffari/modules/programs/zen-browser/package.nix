{
  lib,
  stdenv,
  fetchurl,
  writeText,
  wrapGAppsHook3,
  autoPatchelfHook,
  patchelfUnstable,
  adwaita-icon-theme,
  alsa-lib,
  curl,
  dbus-glib,
  ffmpeg_8,
  gtk3,
  libva,
  libxtst,
  pciutils,
  pipewire,
}:

let
  pname = "zen-browser-unwrapped";
  version = "1.25b";
  binaryName = "zen";
  applicationName = "Zen Browser";

  policiesJson = writeText "zen-policies.json" (
    builtins.toJSON {
      policies = {
        DisableAppUpdate = true;
      };
    }
  );
in
stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/zen-browser/desktop/releases/download/${version}/zen.linux-x86_64.tar.xz";
    hash = "sha256-IhkLkjpT71ZNI3LrA4VfMnxzYSuCffqfCi+VhhHvrv0=";
  };

  nativeBuildInputs = [
    wrapGAppsHook3
    autoPatchelfHook
    patchelfUnstable
  ];

  buildInputs = [
    gtk3
    adwaita-icon-theme
    alsa-lib
    dbus-glib
    libxtst
  ];

  runtimeDependencies = [
    curl
    pciutils
    libva.out
  ];

  appendRunpaths = [
    "${pipewire}/lib"
    "${ffmpeg_8}/lib"
  ];

  # Match Firefox's relrhack relocation handling so patchelf preserves offsets.
  patchelfFlags = [ "--no-clobber-old-sections" ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/zen-browser-${version}"
    cp -r * "$out/lib/zen-browser-${version}"

    mkdir -p "$out/bin"
    ln -s "$out/lib/zen-browser-${version}/${binaryName}" "$out/bin/${binaryName}"

    mkdir -p "$out/lib/zen-browser-${version}/distribution"
    ln -s ${policiesJson} "$out/lib/zen-browser-${version}/distribution/policies.json"

    runHook postInstall
  '';

  passthru = {
    inherit applicationName binaryName gtk3;
    libName = "zen-browser-${version}";
    ffmpegSupport = true;
    gssSupport = true;
  };

  meta = {
    description = "Privacy-focused Firefox-based browser with workspaces and split views";
    homepage = "https://zen-browser.app";
    changelog = "https://github.com/zen-browser/desktop/releases/tag/${version}";
    license = lib.licenses.mpl20;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = binaryName;
  };
}
