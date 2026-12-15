{ ... }:

{
  imports = [
    ./sops.nix
  ];

  # ---------------------------------------------------------
  # 1Password & Authentication
  # ---------------------------------------------------------
  programs._1password.enable = true;

  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "ghiffari" ];
  };

  security.polkit.enable = true;

  # Allow the desktop user to mount only the two fixed NTFS data volumes
  # managed by this host's fileSystems configuration.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      var mountableFilesystems = [
        "6EE23427E233F1C7", // Nexus
        "1842908842906C6E"  // Switch
      ];

      if (subject.user === "ghiffari" &&
          action.id === "org.freedesktop.udisks2.filesystem-mount-system" &&
          mountableFilesystems.indexOf(action.lookup("id.uuid")) !== -1) {
        return polkit.Result.YES;
      }
    });
  '';

  # Restrict sudo to wheel group members and require password authentication
  security.sudo = {
    wheelNeedsPassword = true;
    execWheelOnly = true;

    # Passwordless activation for the single-admin workstation user, scoped to
    # the rebuild entry points only. Everything else still asks for a password.
    # Note: the OpenBot agent sandbox runs with NoNewPrivs, so this does not let
    # the agent escalate; it only removes the prompt in an interactive terminal.
    extraRules = [
      {
        users = [ "ghiffari" ];
        commands = [
          {
            command = "/run/current-system/sw/bin/nixos-rebuild";
            options = [ "NOPASSWD" ];
          }
          {
            command = "/run/current-system/sw/bin/nh";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  # ---------------------------------------------------------
  # Kernel & Filesystem Hardening (Desktop/Gaming Safe)
  # ---------------------------------------------------------
  boot.kernel.sysctl = {
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
    "kernel.yama.ptrace_scope" = 1;
    "kernel.unprivileged_bpf_disabled" = 1;
    "net.core.bpf_jit_harden" = 2;
    "fs.protected_hardlinks" = 1;
    "fs.protected_symlinks" = 1;
    "fs.suid_dumpable" = 0;
  };

  # ---------------------------------------------------------
  # Declarative Secrets Note
  # ---------------------------------------------------------
  # Interactive and user-level secrets use 1Password (`op read` and ~/.1password/agent.sock).
  # System-level declarative secrets use `sops-nix` (configured in `./sops.nix`).
}
