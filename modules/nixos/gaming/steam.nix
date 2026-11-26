{ pkgs, inputs, ... }:

{
  # Steam configuration with DWProton compatibility tools
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    extraCompatPackages = [
      inputs.dwproton.packages.${pkgs.stdenv.hostPlatform.system}.dw-proton
    ];
  };

  # Environment variables for Proton/gaming across sessions
  environment.sessionVariables = {
    # Nonaktifkan xalia (daemon accessibility di Proton yang memakan ~14% CPU)
    PROTON_USE_XALIA = "0";
    # Aktifkan kompilasi shader asinkron di DWProton/DXVK untuk mengurangi stutter
    PROTON_DXVK_GPLASYNC = "1";
  };
}
