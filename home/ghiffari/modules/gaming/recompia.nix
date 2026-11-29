{ pkgs, inputs, ... }:

{
  home.packages = [
    inputs.recompia.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
