# Architecture & Flake Design

GhiffariOS separates host-specific hardware settings, reusable NixOS system modules, and Home Manager user configuration under a single Nix Flake (`flake.nix`).

## Layering Model

| Layer | Location | Responsibility |
|---|---|---|
| Flake | `flake.nix`, `flake.lock` | Inputs, `mkHost` helper, host registration, `devShells`, and `formatter` |
| Host | `hosts/<host>/` | Bootloader, hostname, `stateVersion`, `hardware-configuration.nix`, and hardware modules |
| NixOS Modules | `modules/nixos/` | Reusable system-level services, desktop sessions, security, networking, and users |
| Home Manager | `home/<user>/` | User packages, dotfiles, XDG MIME associations, and desktop preferences |
| Dev Shells | `shells/` | Standalone development environments (`devShells.x86_64-linux.reversing`) |

### `mkHost` & Argument Separation

`flake.nix` defines `mkHost` with parameters `host`, `home`, `username ? "ghiffari"`, and `system ? "x86_64-linux"`:

- NixOS receives `specialArgs = { inherit inputs; };`.
- Home Manager is loaded as a NixOS module (`useGlobalPkgs = true`, `useUserPackages = true`, `backupFileExtension = "backup"`, `overwriteBackup = true`) and receives `home-manager.extraSpecialArgs = { inherit inputs; };`.
- `specialArgs` and `extraSpecialArgs` are kept distinct between NixOS and Home Manager.

## Flake Inputs

| Input | Source | `nixpkgs` Following | Purpose |
|---|---|---|---|
| `nixpkgs` | `github:NixOS/nixpkgs/nixos-26.05` | — | Primary OS and package set |
| `home-manager` | `github:nix-community/home-manager/release-26.05` | Follows `nixpkgs` | User environment management |
| `niri-dots` | `path:/home/ghiffari/Workspace/personal/niri-dots` | Follows `nixpkgs` | `homeManagerModules.default` (`niriDots.fullShell`) |
| `dwproton` | `github:imaviso/dwproton-flake` | Follows `nixpkgs` | DWProton compatibility layer for Steam |
| `latte-dock-ng` | `github:ruizhi-lab/latte-dock-ng` | Follows `nixpkgs` | Wayland-native Latte Dock fork for Plasma 6 |
| `sops-nix` | `github:Mic92/sops-nix` | Follows `nixpkgs` | Declarative age-encrypted secrets |
| `stylix` | `github:nix-community/stylix/release-26.05` | Follows `nixpkgs` | System/user AMOLED dark base16 palette & fonts |
| `recompia` | `github:Dittobyte/Recompia` | Independent (`nixos-unstable` lock) | Recompia package without breaking its pinned toolchain |

## `niri-dots` Local Pin Workflow

Because `niri-dots` is referenced via a local `path:` URL, `ghiffarios/flake.lock` pins a specific snapshot (`narHash`) of `niri-dots`. After any edit inside `/home/ghiffari/Workspace/personal/niri-dots`, run:

```bash
nix flake lock --update-input niri-dots
```

Then inspect `git diff flake.lock` and re-run `nix flake check --no-build` / `nix eval` before building or switching.

## Adding a New Host

1. Generate `hardware-configuration.nix` on the target machine and place host files under `hosts/<new-host>/` (`default.nix`, `hardware-configuration.nix`, and any machine-specific `hardware/*.nix`).
2. Create a Home Manager entrypoint under `home/<new-user>/default.nix`.
3. Register the host in `flake.nix` under `nixosConfigurations` using `mkHost`.
4. Validate with `nix flake check --no-build` and `nixos-rebuild build --flake .#<new-host>` before activation.
