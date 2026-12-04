{ config, lib, ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [
      config.sops.secrets.ssh_hosts.path
    ];

    settings = {
      "*" = {
        identityAgent = "~/.1password/agent.sock";
      };
    };
  };

  sops = {
    age = {
      keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
      generateKey = true;
    };

    secrets.ssh_hosts = {
      sopsFile = ../../../../secrets/ssh.sops.yaml;
      key = "ssh_hosts";
      mode = "0400";
    };
  };

  # Materialize ~/.ssh/config as a regular 0600 user-owned file so OpenSSH
  # does not reject a /nix/store symlink in sandboxed or user-ns environments.
  home.file.".ssh/config".force = true;

  home.activation.materializeSshConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    SSH_CFG="$HOME/.ssh/config"
    if [ -L "$SSH_CFG" ]; then
      TARGET=$(readlink -f "$SSH_CFG")
      $DRY_RUN_CMD rm -f "$SSH_CFG"
      $DRY_RUN_CMD install -m 600 "$TARGET" "$SSH_CFG"
    fi
  '';
}
