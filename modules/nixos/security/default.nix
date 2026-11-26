{ ... }:

{
  # ---------------------------------------------------------
  # 1Password & Authentication
  # ---------------------------------------------------------
  programs._1password.enable = true;

  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "ghiffari" ];
  };

  security.polkit.enable = true;

  # Restrict sudo to wheel group members and require password authentication
  security.sudo = {
    wheelNeedsPassword = true;
    execWheelOnly = true;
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
  # If future systemd services require declarative system-level secrets (e.g., API tokens or
  # VPN pre-shared keys), add `sops-nix` or `agenix` as a flake input (requires user approval
  # before modifying `flake.nix` / `flake.lock`).
}
