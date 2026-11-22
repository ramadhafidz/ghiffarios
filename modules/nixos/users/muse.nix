{ pkgs, ... }:

{
  users.users.muse = {
    isNormalUser = true;
    description = "Muse AI Agent";
    home = "/home/muse";
    createHome = true;
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFFaaq145kd/d1C3k2T6+7aNtN00uY80OMMcH//Z/3Vs hatch"
    ];
  };

  systemd.tmpfiles.rules = [
    "d /home/muse/workspace 0755 muse users -"
  ];
}
