# GhiffariOS

Personal, declarative NixOS configuration managed with **Nix Flakes** and **Home Manager**.

GhiffariOS separates machine-specific hardware configuration, reusable NixOS system modules, and Home Manager user environments, with a dual-session desktop built around **KDE Plasma 6** and **Niri** (with Quickshell via `niri-dots`).

## Overview

- **Declarative system & user management** via NixOS, Flakes, and Home Manager (`useGlobalPkgs = true`).
- **Dual-session desktop**: KDE Plasma 6 (`SDDM`, Klassy, Better Blur DX, Latte Dock NG) alongside Niri (`xwayland-satellite`, `niriDots.fullShell` from `niri-dots`), sharing unified `gnome-keyring` Secret Service credentials.
- **Layered secret management**: interactive user secrets & SSH signing via 1Password (`op`, `~/.1password/agent.sock`), and declarative encrypted secrets via `sops-nix` (`secrets/*.sops.yaml`).
- **Gaming, media & development**: NVIDIA `legacy_580` with an `intel-fallback` specialisation, `dwproton`, `gamemode`, `zramSwap`, custom CLI/TUI/GUI packages, and a standalone Ghidra reversing dev shell.

## Repository Structure

```text
ghiffarios/
├── .agents/                    # Project rules, skills, and subagent definitions
├── .editorconfig               # Formatting conventions
├── .sops.yaml                  # age encryption rules for secrets/
├── AGENTS.md                   # Repository instructions and safety boundaries
├── GEMINI.md                   # Antigravity-specific agent guide
├── README.md
├── Docs/                       # Detailed documentation
│   ├── ARCHITECTURE.md
│   ├── WORKSTATION.md
│   ├── DESKTOP-AND-APPS.md
│   └── SECRETS-AND-MAINTENANCE.md
├── flake.nix                   # Inputs, mkHost builder, hosts, devShells, formatter
├── flake.lock                  # Pinned flake dependencies (including local niri-dots)
├── hosts/
│   └── ghiffari-workstation/
│       ├── default.nix
│       ├── hardware-configuration.nix
│       └── hardware/
│           ├── bluetooth.nix
│           ├── controllers.nix
│           ├── intel-fallback.nix
│           ├── nvidia.nix
│           ├── storage.nix
│           └── udev.nix
├── modules/nixos/
│   ├── core/                   # Base locale, nh, nix-ld, snapper, weekly GC/fstrim
│   ├── desktop/                # SDDM, Plasma 6, Niri, XDG portals, PipeWire, Stylix
│   ├── gaming/                 # GameMode, zram/oomd tuning, gpu-screen-recorder, Steam
│   ├── networking/             # NetworkManager, DoT (systemd-resolved), TCP BBR, firewall
│   ├── security/               # 1Password, polkit NTFS rules, sudo, sysctl, sops-nix
│   ├── services/               # OpenSSH + fail2ban, Tailscale, NetBird, Waydroid
│   └── users/                  # ghiffari, muse, and Zsh shell enablement
├── home/ghiffari/
│   ├── default.nix             # Home Manager entrypoint & niriDots.fullShell
│   └── modules/
│       ├── desktop/            # Plasma theming, dock, blur, keyring, terminals, Niri
│       ├── development/        # git, direnv, neovim, gamedev, reversing, AI tools (openbot, agy, claude-code, omp, orca)
│       ├── gaming/             # Steam/DWProton, Heroic, MangoHud, Recompia
│       └── programs/           # Desktop apps, mpv, ssh, zsh/starship, custom packages
├── secrets/
│   └── ssh.sops.yaml           # sops-encrypted SSH host entries
└── shells/
    └── reversing.nix           # Standalone Ghidra 12.2 + JDK 25 dev shell
```

## Workstation Summary (`ghiffari-workstation`)

| Component | Configuration |
|---|---|
| OS / State Version | NixOS `26.05` (`system.stateVersion = "26.05"`, `home.stateVersion = "26.05"`) |
| Architecture | `x86_64-linux` |
| Main GPU | NVIDIA (`legacy_580`, `/dev/dri/gpu-nvidia` at `0000:01:00.0`) |
| Fallback GPU | Intel iGPU (`intel-fallback` boot specialisation, `/dev/dri/gpu-intel` at `0000:00:02.0`) |
| Desktop Sessions | KDE Plasma 6 + Niri (`niriDots.fullShell` via `niri-dots`) |
| Display Manager | SDDM |
| Bootloader | `systemd-boot` (EFI, limit 10 generations) |
| Storage | LUKS2 + Btrfs (`/`, `subvol=home`, `subvol=nix`) + NTFS automounts (`/media/Nexus`, `/media/Switch`) |

## Documentation

- [Architecture & Flake Layering](Docs/ARCHITECTURE.md) — `flake.nix` inputs, `mkHost`, module boundaries, adding hosts, and `niri-dots` integration.
- [Workstation & System Modules](Docs/WORKSTATION.md) — hardware, GPU specialisations, networking/VPN, gaming tuning, and `shells/reversing.nix`.
- [Desktop Sessions & User Applications](Docs/DESKTOP-AND-APPS.md) — KDE Plasma 6 vs Niri separation, unified `gnome-keyring` Secret Service, custom packages, and dev tooling.
- [Secrets & Maintenance](Docs/SECRETS-AND-MAINTENANCE.md) — 1Password + `sops-nix` workflow, Snapper/GC/Btrfs maintenance, and safe validation rules.

## Build, Validation & Activation

Run commands from `/home/ghiffari/Workspace/personal/ghiffarios`.

### Refresh local `niri-dots` input (required after changing `niri-dots`)

```bash
nix flake lock --update-input niri-dots
```

### Non-activating checks

```bash
nix flake check --no-build
nix eval .#nixosConfigurations.ghiffari-workstation.config.home-manager.users.ghiffari.niriDots
nixos-rebuild build --flake .#ghiffari-workstation
```

### Format Nix files

```bash
nix fmt
```

### Activate configuration (user terminal only)

```bash
sudo nixos-rebuild switch --flake .#ghiffari-workstation
```

Also available via the Zsh alias `update` or `nh os switch` (`programs.nh.flake` points to this repository).

## Safety Notes

- Never commit secrets, raw keys, or private SSH host details (keep encrypted under `secrets/*.sops.yaml`).
- Never stage, overwrite, or delete `hosts/ghiffari-workstation/hardware-configuration.nix.local`.
- Always validate with `nix flake check --no-build` and review diffs before activating or committing.
