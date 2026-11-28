{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  git,
  mpv,
  openssl,
  yt-dlp,
}:

rustPlatform.buildRustPackage rec {
  pname = "ytmusic-tui";
  version = "0.2.1";

  src = fetchFromGitHub {
    owner = "WakaTaira";
    repo = "ytmusic-tui";
    rev = "v${version}";
    hash = "sha256-4GQWj2S4yUOpPWHQGrRDX/ES/XKA8wFIwmea0+kT07w=";
  };

  cargoHash = "sha256-EycShK6s3MHyScBN3ar49I6KEYku2Y+COWTQ4ZNFzJc=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
    git
  ];

  buildInputs = [
    mpv
    openssl
  ];

  cargoBuildFlags = [ "-p" "ytmusic-tui" ];

  postInstall = ''
    wrapProgram $out/bin/ytmusic-tui \
      --prefix PATH : ${lib.makeBinPath [ yt-dlp ]}
  '';

  doCheck = false;

  meta = {
    description = "YouTube Music TUI client — browse, search, queue, and play from the terminal";
    homepage = "https://github.com/WakaTaira/ytmusic-tui";
    changelog = "https://github.com/WakaTaira/ytmusic-tui/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "ytmusic-tui";
    platforms = lib.platforms.linux;
  };
}
