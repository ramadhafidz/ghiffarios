{
  lib,
  fetchurl,
  runCommand,
  buildFHSEnv,
  stdenv,
  zlib,
  nodejs_24,
  curl,
  ripgrep,
}:

let
  pname = "opencode-hop";
  version = "2.4.5";

  rawBin = fetchurl {
    url = "https://github.com/TkgJamuKeliling/opencode-hop/releases/download/v${version}/opencode-hop-linux-x64";
    hash = "sha256-JOvAX/nBts3FnhUPUow7ZCZVoRPYm33uVX6AU6sDoc8=";
  };

  opencodeHopBin = runCommand "${pname}-bin-${version}" { } ''
    install -m755 -D ${rawBin} $out/bin/opencode-hop
  '';
in
# opencode-hop is distributed as a Bun single-file executable; patchelf/strip can
# corrupt its embedded trailer offsets. buildFHSEnv preserves the binary byte-for-byte
# while providing glibc, libstdc++, zlib, and Node.js 24 (required by the account helper).
buildFHSEnv {
  name = pname;
  targetPkgs = _: [
    stdenv.cc.cc.lib
    zlib
    nodejs_24
    curl
    ripgrep
  ];
  runScript = "${opencodeHopBin}/bin/opencode-hop";

  meta = {
    description = "Unofficial opencode build with free-tier key rotation, model combos, and RTK";
    homepage = "https://github.com/TkgJamuKeliling/opencode-hop";
    changelog = "https://github.com/TkgJamuKeliling/opencode-hop/releases/tag/v${version}";
    license = lib.licenses.mit;
    mainProgram = "opencode-hop";
    platforms = [ "x86_64-linux" ];
  };
}
