# GhiffariOS — Agent Instructions (Antigravity)

The root `AGENTS.md` is the source of truth for project identity, architecture,
and approval boundaries. This file provides Antigravity-specific operating notes.

## Read first
1. `AGENTS.md` (repository root)
2. Relevant rule files in `.agents/rules/RULES.md`
3. Relevant skill in `.agents/skills/` before touching its area

## Agents
Custom subagents live in `.agents/agents/`:
- `nix-architect` — repository structure and module design
- `nix-implementer` — writing and refactoring Nix configuration
- `desktop-specialist` — KDE Plasma 6 and Niri desktop environment configuration
- `app-integrator` — adding applications at the correct scope
- `gaming-specialist` — gaming optimization, Proton/Wine, MangoHud, and GameMode
- `security-specialist` — security hardening, SSH, 1Password, `sops-nix`, polkit, and secrets
- `reviewer` — correctness, safety, and regression review

## Skills
Project skills live in `.agents/skills/<name>/SKILL.md`. Read the matching skill
before modifying that area; they encode validated project conventions:
- `ghiffarios-architecture` — Repository layering, module boundaries, and where configuration belongs
- `nixos-module-management` — Conventions for writing NixOS modules, flakes, packages, and secrets
- `app-installation` — How to add applications at the correct scope (system vs user level)
- `kde-ricing` — KDE Plasma 6 and Niri dual-session desktop customization conventions
- `hardware-management` — Rules for host hardware configuration, GPU, boot, and kernel settings
- `gaming-setup` — Conventions for GameMode, MangoHud HUD layouts, Proton/Wine, and gaming tuning
- `dev-environments` — Conventions for project dev shells, direnv with nix-direnv caching, and dev tools
- `system-maintenance` — Procedures for SSD fstrim, Btrfs scrub, Nix store garbage collection, and deduplication
- `security-and-secrets` — Conventions for 1Password integration, SSH agent, Git commit signing, and firewall rules
- `system-validation` — Non-activating validation and activation boundaries for NixOS changes
- `custom-packaging` — Conventions for writing, wrapping, patching, and updating custom Nix derivations
- `networking-and-services` — Conventions for NetworkManager, DNS-over-TLS, TCP BBR, VPN meshes, and system services
