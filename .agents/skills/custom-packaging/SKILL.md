---
name: custom-packaging
description: Conventions for writing, wrapping, patching, and updating custom Nix derivations in GhiffariOS.
---

# Custom Packaging

Conventions for packaging custom or out-of-tree applications and plugins in GhiffariOS.

## Directory & File Layout

- **User-level custom apps/tools**: Place in `home/ghiffari/modules/programs/<name>/` (or `home/ghiffari/modules/development/<name>/` for dev tools):
  - `package.nix`: Pure derivation using `callPackage` arguments (`{ lib, stdenv, fetchFromGitHub, ... }:`).
  - `default.nix`: Home Manager module importing the package via `pkgs.callPackage ./package.nix { }` and adding it to `home.packages` (plus any user config/aliases).
- **System-level custom packages/plugins**: Place in `modules/nixos/<area>/packages/<name>.nix` (e.g., `modules/nixos/desktop/packages/kwin-effects-better-blur-dx.nix` and any accompanying `.patch` files).

## Core Guidelines

1. **Use `pkgs.callPackage` & Explicit Inputs**:
   - Keep `package.nix` self-contained and parameterized so it can be called cleanly from `default.nix`.
   - Always include `meta` (`description`, `homepage`, `license`, `platforms` or `mainProgram` where applicable).

2. **Runtime Dependencies & Wrappers**:
   - Never rely on ambient `PATH` or global system libraries for custom binaries.
   - For CLI/script wrappers, use `pkgs.makeWrapper` (`wrapProgram $out/bin/<name> --prefix PATH : ${lib.makeBinPath [ ... ]}`).
   - For GTK4/libadwaita apps, use `wrapGAppsHook4` and append runtime tools via `gappsWrapperArgs+=(--prefix PATH : ${lib.makeBinPath [ ... ]})` in `preFixup`.
   - For prebuilt binaries or AppImages/tarballs, use `autoPatchelfHook` (or `buildFHSEnv` when needed) and declare all required shared libraries in `buildInputs`.

3. **Hashes & Version Updates**:
   - Use SRI hashes (`sha256-...`) for `fetchFromGitHub`, `fetchurl`, `fetchzip`, and `cargoHash`/`npmDepsHash`.
   - Never use `lib.fakeHash` in committed code; always compute or verify the real hash with `nix build` / `nix-prefetch-url`.
   - Avoid modifying `flake.lock` just to add a standalone package unless a flake input is strictly necessary.

4. **Patches & Desktop Entries**:
   - Keep local `.patch` files alongside the derivation (e.g., `modules/nixos/desktop/packages/*.patch`) and document *why* the patch exists.
   - Install `.desktop` files and icons into `$out/share/applications/` and `$out/share/icons/hicolor/...` in `postInstall` / `installPhase` so GUI launchers integrate cleanly with KDE Plasma and Niri.

5. **Validation**:
   - Always validate with `nix flake check --no-build` and build the specific derivation (`nix build` or `nixos-rebuild build`) before considering the package complete.
