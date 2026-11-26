---
name: networking-and-services
description: Conventions for NetworkManager, DNS-over-TLS, TCP BBR, VPN meshes (NetBird/Tailscale), and system services in GhiffariOS.
---

# Networking & Services

Conventions for network configuration, DNS, VPN tunnels, and background system services in GhiffariOS.

## Module Layout

- **Networking**: `modules/nixos/networking/default.nix` — NetworkManager, `systemd-resolved` (DNS-over-TLS), TCP BBR/sysctl tuning, Avahi/mDNS, and SpoofDPI.
- **Services**: `modules/nixos/services/` — modular service files (`ssh.nix`, `netbird.nix`, `tailscale.nix`, `waydroid.nix`) imported via `modules/nixos/services/default.nix`.

## Core Guidelines

1. **DNS & NetworkManager**:
   - `networking.networkmanager.dns = "systemd-resolved"` with `services.resolved` configured for `DNSOverTLS = "true"` and `DNSSEC = "allow-downgrade"`.
   - Keep Ethernet route metric lower than Wi-Fi (`100` vs `300`) so wired connections are preferred automatically.
   - Keep Wi-Fi powersave disabled (`wifi.powersave = false`) and MAC randomization off (`macAddress = "permanent"`) on the workstation for stable LAN/SSH behavior.

2. **VPN Mesh & Firewall Boundaries**:
   - Trust only explicit VPN tunnel interfaces in `networking.firewall.trustedInterfaces` (`"wt0"` for NetBird, `config.services.tailscale.interfaceName` for Tailscale).
   - Keep `networking.firewall.checkReversePath = "loose"` for asymmetric routing compatibility with VPN meshes.
   - Keep `services.openssh.openFirewall = false` so SSH is reachable only over trusted VPN interfaces, not exposed on public/LAN interfaces.
   - Document any opened port (`allowedTCPPorts` / `allowedUDPPorts`) with its purpose.

3. **Kernel & Latency Tuning**:
   - Network performance (`tcp_bbr`, `fq`, `tcp_fastopen`, buffer sizes) and network stack hardening (`tcp_syncookies`, disabled ICMP redirects/source routing) live in `modules/nixos/networking/default.nix`.
   - Avoid duplicating `boot.kernel.sysctl` keys across `networking/default.nix` and `security/default.nix` (keep network `net.*` keys in `networking/`, kernel/fs keys in `security/`).

4. **Services & Containers**:
   - Keep each distinct daemon in its own file under `modules/nixos/services/<service>.nix` and import it from `modules/nixos/services/default.nix`.
   - Validate changes non-destructively with `nix flake check --no-build` before activating.
