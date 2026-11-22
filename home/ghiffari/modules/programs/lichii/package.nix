{
  appimageTools,
  fetchurl,
  lib,
}:

appimageTools.wrapType2 rec {
  pname = "lichii";
  version = "build-366";

  src = fetchurl {
    url = "https://github.com/zortos293/Lichii/releases/download/${version}/lichii-linux-x86_64-pgo.AppImage";
    hash = "sha256-sA/HDHFkrqsCMal49avA0UnDY03MH5qzfljw5L06xZg=";
  };

  meta = {
    description = "Experimental Nintendo Switch and Switch 2 emulator";
    homepage = "https://github.com/zortos293/Lichii";
    license = lib.licenses.gpl3Only;
    mainProgram = "lichii";
    platforms = [ "x86_64-linux" ];
  };
}
