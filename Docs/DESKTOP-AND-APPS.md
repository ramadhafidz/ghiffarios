# Desktop Sessions & User Applications

GhiffariOS supports two desktop sessions managed from SDDM (`modules/nixos/desktop/default.nix`) while keeping session-specific configuration cleanly separated in Home Manager (`home/ghiffari/`).

## Dual-Session Desktop Architecture

### System Layer (`modules/nixos/desktop/`)

- `default.nix`:
  - Enables `services.displayManager.sddm`, `services.desktopManager.plasma6`, `programs.niri`, `services.gvfs`, PipeWire audio (`alsa`, 32-bit ALSA, `pulse`), and `rtkit`.
  - Exposes `applications.menu` from `plasma-workspace` at `/etc/xdg/menus/applications.menu` so Dolphin/KIO resolves menus outside Plasma.
  - Configures XDG portals:
    - `xdg.portal.config.kde`: routes `org.freedesktop.impl.portal.Secret` to `gnome-keyring`.
    - `xdg.portal.config.niri`: routes `org.freedesktop.impl.portal.ScreenCast` to `gnome`.
  - Installs `klassy`, custom `kwin-effects-better-blur-dx` (with `kwin-effects-better-blur-dx-no-transform-blur.patch`), and `kde-rounded-corners`.
- `stylix.nix`: AMOLED black base16 palette (`000000`–`ffffff`), `JetBrainsMono Nerd Font`, `Inter`, `Noto Serif`, `Noto Color Emoji`, and `Breeze_Light` cursor.

### Plasma 6 Session (`home/ghiffari/modules/desktop/`)

- `stylix.targets.{qt,kde}.enable = false` preserves custom KDE Plasma styling.
- `global-theme.nix`: installs custom Look-and-Feel `org.ghiffari.klassydarkwhitesur.desktop` (`OpalFruitsDark`, `Mkos-Big-Sur-Night` icons, `Klassy` widget/window decoration, `kite-dark` Plasma theme).
- `blur.nix` & `animations.nix`: configures Better Blur DX, ShapeCorners (`CornerRadius 10`), Scale/Magic Lamp/Wobbly Windows effects, and KWin opacity window rules via `kwriteconfig6`.
- `dock.nix`: runs `latte-dock-ng --replace` as a `systemd` user service bound to `plasma-workspace.target`.
- `konsole.nix`: Moonfly color scheme and `ghiffari.profile` (`Hurmit Nerd Font Mono`).

### Niri Session (`home/ghiffari/modules/desktop/niri.nix` & `niri-dots`)

- `home/ghiffari/default.nix` imports `inputs.niri-dots.homeManagerModules.default` and enables `niriDots.fullShell.enable = true`.
- `niri.nix` installs `xwayland-satellite`, writes `~/.config/niri/config.kdl` (gaps `12`, `center-focused-column "always"`, struts `left 8`/`right 8`, `Mod+E` → `thunar`, `Mod+Space` → `krunner`, `Mod+D` → `niri-dots-shell ipc call shortcut_launcher trigger`, direct `spawn` for `wpctl`/`playerctl` media keys, and `clip-to-geometry false` for `steam_app_*`/`gamescope`), overrides `blueman.desktop` and `org.kde.kdeconnect.daemon.desktop` with `NotShowIn=niri;` in `~/.config/autostart/`, and isolates Niri MIME defaults in `~/.config/niri-mimeapps.list` (`thunar.desktop` for directories, `zen.desktop` for HTTP/HTTPS/HTML).

### Unified Secret Service Across Both Sessions

- `home/ghiffari/modules/desktop/keyring.nix` disables KDE `ksecretd`'s `org.freedesktop.secrets` D-Bus claiming in `~/.config/kwalletrc`, allowing `gnome-keyring-daemon` (enabled via `programs.niri.enable`) to serve Secret Service in both Plasma 6 and Niri.
- `home/ghiffari/modules/programs/default.nix` (`withPasswordStore`) and `home/ghiffari/modules/development/openbot/default.nix` wrap Chromium/Electron apps (`brave`, `discord`, `vesktop`, `vscodium`, `openbot`) with `--password-store=gnome-libsecret` so credentials stay consistent across sessions.

## User Applications, Gaming & Development (`home/ghiffari/modules/`)

- **Programs (`programs/`)**:
  - Standard & wrapped apps in `default.nix`: `brave`, `discord`, `vesktop`, `vscodium`, `telegram-desktop`, `qbittorrent`, `pear-desktop`, `scrcpy`, `android-tools`, `gpu-screen-recorder-gtk`, `thunar`, `sigil`, `pandoc`, `poppler-utils`, `unrar`, `p7zip`.
  - Custom derivations (`package.nix` + `default.nix`): `ani-cli-rs` (with `indonesian-subs.lua` mpv script), `wibu-cli`, `lichii`, `ytmusic-tui`, `zen-browser` (`wrapFirefox` + `ffmpeg_8`), and `artcraft`.
  - `mpv.nix`: `vo = "gpu-next"`, `hwdec = "auto-safe"`, `uosc`/`thumbfast`/`mpris`, `yts` CLI wrapper, and `xdg.mimeApps` binding video MIME types to `mpv.desktop`.
  - `zsh.nix` & `fastfetch.nix`: Oh My Zsh + Starship prompt, `pokefetch` startup banner, `update` rebuild alias, and `proxy-on`/`proxy-off`/`proxy-status` helpers.
- **Development (`development/`)**:
  - `direnv.nix` (`nix-direnv`), `neovim/` (`config/*.lua`), `git.nix` (1Password `op-ssh-sign` + `gitOpenBotWrapper`), `tools.nix` (`lazygit`, `eza`, `ripgrep`, `fd`, `bat`, `gh`, `jq`, `uv`, `nix-dev-init`), `gamedev.nix` (`godot_4-mono`, `unityhub` with `libtinfo` + `ocl-icd`), `reversing.nix` (`gdb`, `rizin`, `binwalk`, `yara`, `wabt`, `patchelf`, `upx`), and AI/agent tools (`agy/`, `claude-code/`, `omp/`, `openbot/`, `orca/`).
- **Gaming (`gaming/`)**:
  - `steam.nix` (`wine64`, `winetricks`, `protonup-qt`, `vulkan-tools`, `DWProton`), `heroic.nix`, `mangohud.nix` (compact horizontal HUD scoped to NVIDIA `0000:01:00.0`), and `recompia.nix`.
