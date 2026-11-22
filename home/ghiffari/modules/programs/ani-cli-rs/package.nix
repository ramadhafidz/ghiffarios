{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage rec {
  pname = "ani-cli-rs";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "vorlie";
    repo = "ani-cli-rs";
    rev = version;
    hash = "sha256-81zh03YSDlx7r0L8y4PFmnA94DqH/NCShWnDuKlRpLk=";
  };
  cargoHash = "sha256-GomS89AOkoauHrFAHIY+Ozz4R58S6VShjFyxAi1Sf+E=";

  # The suite mixes network-backed provider tests with `--demo-mode`, which is
  # compiled only with debug assertions; running it offline in the sandbox is
  # not meaningful. Upstream CI covers it.
  doCheck = false;

  meta = {
    description = "Browse, play, and download anime from Anikoto providers";
    homepage = "https://github.com/vorlie/ani-cli-rs";
    changelog = "https://github.com/vorlie/ani-cli-rs/releases/tag/v${version}";
    license = lib.licenses.gpl3Only;
    mainProgram = "ani-cli-rs";
    platforms = lib.platforms.linux;
  };
}
