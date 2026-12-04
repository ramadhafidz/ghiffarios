{ pkgs }:

let
  ghidra-12_2 =
    (pkgs.ghidra-bin.override {
      openjdk21 = pkgs.jdk25;
    }).overrideAttrs
      (old: rec {
        version = "12.2";
        src = pkgs.fetchzip {
          url = "https://github.com/NationalSecurityAgency/ghidra/releases/download/Ghidra_${version}_build/ghidra_${version}_PUBLIC_20261016.zip";
          hash = "sha256-ueJ5zUytJsXR6S3o/s/Qgp+MBWKFKsu3jhWQstTpqeI=";
        };
      });
in
pkgs.mkShell {
  packages = [
    ghidra-12_2
    pkgs.jdk25
  ];

  env = {
    GHIDRA_INSTALL_DIR = "${ghidra-12_2}/lib/ghidra";
    JAVA_HOME = pkgs.jdk25.home;
  };
}
