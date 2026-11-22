{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
}:

rustPlatform.buildRustPackage rec {
  pname = "wibu-cli";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "Panz-08";
    repo = "wibu-cli";
    rev = "v${version}";
    hash = "sha256-ydfKkXX8bpyuZfdYrwlSZdS5Lb/i0MlfSdEZdVg+wRA=";
  };

  nativeBuildInputs = [ pkg-config ];

  # reqwest pulls native-tls through its default feature set.
  buildInputs = [ openssl ];

  cargoHash = "sha256-die+bleXzGfOEbgAzZgNKW56E/a157s3GcIVmYBHErc=";

  # Upstream ships no test suite that can run offline; the sources it scrapes
  # are network-only.
  doCheck = false;

  meta = {
    description = "Stream anime, Japanese movies/dramas, and tokusatsu with Indonesian subtitles";
    homepage = "https://github.com/Panz-08/wibu-cli";
    changelog = "https://github.com/Panz-08/wibu-cli/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "wibu-cli";
    platforms = lib.platforms.linux;
  };
}
