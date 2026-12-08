# Secrets & System Maintenance

## Secrets Architecture

GhiffariOS keeps all sensitive values out of Git history and raw Nix store paths using two complementary mechanisms:

### 1. 1Password (Interactive & User Signing)

- Enabled system-wide in `modules/nixos/security/default.nix` (`programs._1password.enable = true`, `programs._1password-gui.enable = true`, `polkitPolicyOwners = [ "ghiffari" ]`).
- User SSH authentication (`home/ghiffari/modules/programs/ssh.nix`) sets `identityAgent = "~/.1password/agent.sock"`.
- Git commit signing (`home/ghiffari/modules/development/git.nix`) uses `gpg.format = "ssh"` with `${pkgs._1password-gui}/bin/op-ssh-sign`.
- `gitOpenBotWrapper` in `git.nix` automatically rewrites `git@github.com:` / `ssh://git@github.com/` to `https://github.com/` only when `OPENBOT_AGENT_PROCESS` is set so background agent processes do not trigger interactive 1Password prompts.

### 2. `sops-nix` (Declarative Encrypted Secrets)

- Configured at the system level in `modules/nixos/security/sops.nix` (`age` + `sops` packages, system key at `/var/lib/sops-nix/key.txt` with `generateKey = true`).
- Encryption rules live in `.sops.yaml` (`^secrets/[^/]+\.sops\.yaml$`), and `.gitignore` ignores everything under `secrets/*` except `!secrets/*.sops.yaml`.
- User SSH host entries live in `secrets/ssh.sops.yaml` and are decrypted at user activation by `home/ghiffari/modules/programs/ssh.nix` (`config.sops.secrets.ssh_hosts.path`, key file `~/.config/sops/age/keys.txt`).
- `home/ghiffari/modules/programs/ssh.nix` also materializes `~/.ssh/config` as a regular `0600` file via `home.activation.materializeSshConfig` so OpenSSH does not reject `/nix/store` symlinks.

## System Hardening & Polkit

- `modules/nixos/security/default.nix` enforces `wheelNeedsPassword = true`, `execWheelOnly = true`, kernel/filesystem `sysctl` hardening (`kptr_restrict = 2`, `dmesg_restrict = 1`, `yama.ptrace_scope = 1`, `unprivileged_bpf_disabled = 1`, `bpf_jit_harden = 2`, `suid_dumpable = 0`), and a scoped polkit rule allowing `ghiffari` to mount only the two fixed NTFS volumes (`Nexus` and `Switch`).

## Maintenance & Snapshots

- **Nix Store GC & Optimise (`modules/nixos/core/default.nix`)**: runs weekly (`--delete-older-than 7d`) while keeping the latest 10 system generations in `/nix/var/nix/profiles/system`, plus automatic store deduplication (`nix.optimise.automatic = true`).
- **Storage Health (`modules/nixos/core/default.nix`)**: weekly `services.fstrim` and monthly `services.btrfs.autoScrub` on `/`.
- **Home Snapshots (`modules/nixos/core/snapshots.nix`)**: `services.snapper.configs.home` takes hourly snapshots of `/home` (requires `/home/.snapshots` subvolume created once manually).

## Safe Validation Workflow

Always run non-activating checks before running `sudo nixos-rebuild switch` in your terminal:

```bash
# 1. If niri-dots changed, refresh local input lock first
nix flake lock --update-input niri-dots

# 2. Evaluate flake outputs without building
nix flake check --no-build

# 3. Inspect affected Home Manager / NixOS options
nix eval .#nixosConfigurations.ghiffari-workstation.config.home-manager.users.ghiffari.niriDots

# 4. Build system closure without activating
nix build --no-link .#nixosConfigurations.ghiffari-workstation.config.system.build.toplevel
```
