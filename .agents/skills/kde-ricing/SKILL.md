---
name: kde-ricing
description: KDE Plasma 6 and Niri dual-session desktop theming, appearance, and customization conventions. Use when changing desktop appearance or behavior.
---

# Desktop Ricing (KDE Plasma 6 & Niri)

- Split settings: session-critical (SDDM, Plasma 6, `programs.niri.enable`, XDG portals, Stylix base16) in `modules/nixos/desktop/`; appearance and user preferences in `home/ghiffari/modules/desktop/`.
- Keep dual-session configuration cleanly separated:
  - **Plasma 6**: `blur.nix`, `animations.nix`, `global-theme.nix`, `dock.nix` (`latte-dock-ng`), `konsole.nix`.
  - **Niri**: `niri.nix` (`niri/config.kdl`, `niri-mimeapps.list`, `xwayland-satellite`) and `niriDots.fullShell` in `home/ghiffari/default.nix` (sourced from `inputs.niri-dots`).
  - **Shared**: `keyring.nix` (`ksecretd` Secret Service disabled in favor of `gnome-keyring`), `fonts.nix`, `kitty.nix`.
- Inspect the current desktop module tree before editing; do not assume option names.
- Never introduce Stylix targets into `niri-dots` or break Plasma defaults when adjusting `niri-mimeapps.list`.
- Test non-actively; a broken session change can lock out the desktop.
