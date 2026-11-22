{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  wrapGAppsHook4,
  gtk4,
  libadwaita,
  mpv,
  openssl,
  glib,
  yt-dlp,
}:

rustPlatform.buildRustPackage rec {
  pname = "harv";
  version = "0.2.2";

  src = fetchFromGitHub {
    owner = "iskaa02";
    repo = "harv";
    rev = "v${version}";
    hash = "sha256-jkc0abwm0NRGpyX7DUf8K224NtU6EerkbTCgOFakUQ0=";
  };

  cargoHash = "sha256-D0+Mfw4jcqP8VoVRSMSYrah01l/Wb1h0/cCSUqWm/OU=";

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
    mpv
    openssl
    glib
  ];

  cargoBuildFlags = [ "-p" "harv" ];

  postInstall = ''
    install -Dm644 packaging/dev.harv.Harv.desktop $out/share/applications/dev.harv.Harv.desktop
    install -Dm644 packaging/dev.harv.Harv.svg $out/share/icons/hicolor/scalable/apps/dev.harv.Harv.svg
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix PATH : ${lib.makeBinPath [ yt-dlp ]}
    )
  '';

  doCheck = false;

  meta = {
    description = "GTK4 YouTube Music player with Apple-Music-style synced lyrics";
    homepage = "https://github.com/iskaa02/harv";
    changelog = "https://github.com/iskaa02/harv/releases/tag/v${version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "harv";
    platforms = lib.platforms.linux;
  };
}
