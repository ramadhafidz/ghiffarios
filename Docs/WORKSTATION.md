# Workstation & System Modules

This document summarizes the active host configuration (`hosts/ghiffari-workstation/`) and reusable system modules (`modules/nixos/`).

## Host Configuration (`hosts/ghiffari-workstation/`)

- **Boot & Hostname (`default.nix`)**: `systemd-boot` with EFI variable updates (`configurationLimit = 5` in `modules/nixos/core/default.nix`), hostname `ghiffari-workstation`, `system.stateVersion = "26.05"`.
- **Filesystems (`hardware-configuration.nix`)**: LUKS2 encrypted root device (`luks-98dfc9e4-d38b-4a02-97ac-d26a84f09386`) on Btrfs with subvolumes for `/`, `/home` (`subvol=home`), and `/nix` (`subvol=nix`), plus `/boot` (`vfat`), `kvm-intel`, and Intel microcode updates.
- **Local Backup (`hardware-configuration.nix.local`)**: Untracked and gitignored machine backup; must never be overwritten, staged, or deleted.
- **GPU & Specialisation**:
  - `hardware/nvidia.nix`: enables `hardware.graphics` (64-bit & 32-bit), sets `services.xserver.videoDrivers = [ "nvidia" ]`, `hardware.nvidia.branch = "legacy_580"` (`open = false`, `modesetting.enable = true`, `nvidiaSettings = true`), and sets `KWIN_DRM_DEVICES = "/dev/dri/gpu-nvidia"`.
  - `hardware/intel-fallback.nix`: defines `specialisation.intel-fallback` forcing `modesetting`, `KWIN_DRM_DEVICES = "/dev/dri/gpu-intel"`, and blacklisting `nouveau`/`nvidia*` kernel modules.
  - `hardware/udev.nix`: binds PCI `0000:01:00.0` to `/dev/dri/gpu-nvidia` and `0000:00:02.0` to `/dev/dri/gpu-intel`.
- **Peripherals & Data Drives**:
  - `hardware/bluetooth.nix`: BlueZ `Experimental = true`, `ClassicBondedOnly = false` (DualShock 3/clone compatibility), `AutoEnable = true`, and `services.blueman.enable = true`.
  - `hardware/controllers.nix`: `hardware.uinput`, `hardware.steam-hardware`, `game-devices-udev-rules`, `sixpair`, `jstest-gtk`, `evtest`.
  - `hardware/storage.nix`: NTFS (`ntfs3`) automounts at `/media/Nexus` and `/media/Switch` (`nofail`, `x-systemd.automount`, `x-systemd.device-timeout=5s`).

## Reusable NixOS Modules (`modules/nixos/`)

### Core (`modules/nixos/core/`)

- `default.nix`: `Asia/Jakarta` timezone, `en_US.UTF-8` locale, `programs.git`, `programs.firefox`, flakes enabled, `allowUnfree = true`, weekly `nix.gc` (`--delete-older-than 7d`, retaining last 5 system generations), `nix.optimise.automatic = true`, weekly `fstrim`, and monthly `btrfs.autoScrub` on `/`.
- `nh.nix`: `programs.nh.enable = true` pointing `flake` to `/home/ghiffari/Workspace/personal/ghiffarios`.
- `nix-ld.nix`: dynamic linker libraries `stdenv.cc.cc`, `zlib`, `glib`, `libglvnd`, and `libtinfo`.
- `snapshots.nix`: `services.snapper.configs.home` with hourly snapshots (`ALLOW_USERS = [ "ghiffari" ]`, timeline retention 5 hourly / 7 daily / 4 weekly / 3 monthly).

### Networking & Services (`modules/nixos/networking/`, `services/`)

- `networking/default.nix`: NetworkManager (wired metric `100`, Wi-Fi metric `300`, powersave off, permanent MAC), `systemd-resolved` with Cloudflare DNS-over-TLS as system DNS, `tcp_bbr` + `fq` congestion control, and incoming firewall (`checkReversePath = "loose"` for VPNs). Global resolved DNS does not claim `~.`, so Tailscale's catch-all DNS route takes precedence while enabled. DHCP DNS remains available to NetworkManager; without Tailscale, eligible per-link DNS may be queried alongside Cloudflare and must support strict DoT. Quad9 `FallbackDNS` is used only when no other DNS server configuration is known, not as failover on Cloudflare timeouts.
- `services/ssh.nix`: OpenSSH on port 22 with `openFirewall = false` (VPN-only reachability), key-only authentication (`PermitRootLogin = "no"`, `AllowUsers = [ "ghiffari" "muse" ]`), and `services.fail2ban` (`maxretry = 5`, `bantime = "1h"`).
- `services/tailscale.nix` & `services/netbird.nix`: Tailscale and NetBird (`useRoutingFeatures = "both"`, trusting `wt0` and `tailscale0`). Tailscale keeps `--accept-dns=true` for MagicDNS, search domains, and tailnet-defined public/split DNS; no logout, route reset, or tailnet-wide DNS change is performed. Known public resolvers can be upgraded to DoH by Tailscale, but this is not a strict encrypted-only policy. These settings take effect on an explicitly approved rebuild; existing Tailscale authentication state is retained.
- `services/waydroid.nix`: `virtualisation.waydroid` using `pkgs.waydroid-nftables`.

### Gaming (`modules/nixos/gaming/`)

- `gamemode.nix`: GameMode (`renice = 10`, `desiredgov = "performance"`, GPU device `0`).
- `performance.nix`: `zramSwap` (`zstd`, `memoryPercent = 100`), `systemd.oomd` enabled on root/user/system slices, `vm.swappiness = 180`, `vm.page-cluster = 0`, `kernel.split_lock_mitigate = 0`.
- `recorder.nix`: `programs.gpu-screen-recorder.enable = true`.
- `steam.nix`: `programs.steam` (`remotePlay.openFirewall = true`, `dw-proton` in `extraCompatPackages`), `PROTON_USE_XALIA = "0"`, `PROTON_DXVK_GPLASYNC = "1"`.

### Users (`modules/nixos/users/`)

- `ghiffari.nix`: primary user (`gamemode`, `networkmanager`, `wheel`, `zsh`).
- `muse.nix`: dedicated SSH user `muse` (`/home/muse`, `/home/muse/workspace`, `zsh`, authorized SSH key).
- `shell.nix`: enables `programs.zsh` system-wide.

## Standalone Dev Shells (`shells/`)

- `shells/reversing.nix`: exposed as `devShells.x86_64-linux.reversing`; provides Ghidra `12.2` overridden onto `pkgs.jdk25` with `GHIDRA_INSTALL_DIR` and `JAVA_HOME` configured. Enter via `nix develop .#reversing`.
