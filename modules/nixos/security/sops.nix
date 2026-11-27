{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    age
    sops
  ];

  # Automatic age key generation for system-level sops-nix decryption.
  # Separate from 1Password (~/.1password/agent.sock and `op` CLI).
  sops.age = {
    keyFile = "/var/lib/sops-nix/key.txt";
    generateKey = true;
  };
}
