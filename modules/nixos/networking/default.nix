{ pkgs, ... }:

{
  # ---------------------------------------------------------
  # Network Management (NetworkManager)
  # ---------------------------------------------------------
  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";
    plugins = with pkgs; [
      networkmanager-openvpn
    ];
    wifi = {
      powersave = false;
      macAddress = "permanent";
      scanRandMacAddress = false;
    };
    ethernet.macAddress = "permanent";
    settings = {
      "connection-ethernet" = {
        "match-device" = "type:ethernet";
        "ipv4.route-metric" = 100;
        "ipv6.route-metric" = 100;
      };
      "connection-wifi" = {
        "match-device" = "type:wifi";
        "ipv4.route-metric" = 300;
        "ipv6.route-metric" = 300;
      };
    };
  };

  # ---------------------------------------------------------
  # DNS-over-TLS (DoT via systemd-resolved)
  # System DNS when no VPN DNS route takes precedence.
  # ---------------------------------------------------------
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSOverTLS = "true";
      DNSSEC = "allow-downgrade";
      # Do not claim ~.: Tailscale owns the catch-all while its DNS is enabled.
      # More-specific VPN DNS routes (including MagicDNS) remain authoritative.
      # Used only when no global/per-link DNS servers are known, not on timeout.
      FallbackDNS = [
        "9.9.9.9#dns.quad9.net"
        "149.112.112.112#dns.quad9.net"
        "2620:fe::fe#dns.quad9.net"
        "2620:fe::9#dns.quad9.net"
      ];
    };
  };

  networking.nameservers = [
    "1.1.1.1#cloudflare-dns.com"
    "1.0.0.1#cloudflare-dns.com"
    "2606:4700:4700::1111#cloudflare-dns.com"
    "2606:4700:4700::1001#cloudflare-dns.com"
  ];

  # ---------------------------------------------------------
  # Kernel & Latency Optimization (TCP BBR + Fair Queueing)
  # Low bufferbloat for gaming & simultaneous dev downloads
  # ---------------------------------------------------------
  boot.kernelModules = [ "tcp_bbr" ];
  boot.kernel.sysctl = {
    "net.ipv4.tcp_congestion_control" = "bbr";
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_fastopen" = 3;
    "net.ipv4.tcp_slow_start_after_idle" = 0;
    "net.ipv4.tcp_mtu_probing" = 1;

    # Buffer tuning for high-throughput downloads
    "net.core.rmem_max" = 16777216;
    "net.core.wmem_max" = 16777216;
    "net.ipv4.tcp_rmem" = "4096 87380 16777216";
    "net.ipv4.tcp_wmem" = "4096 65536 16777216";

    # Network stack hardening
    "net.ipv4.tcp_syncookies" = 1;
    "net.ipv4.conf.all.accept_redirects" = 0;
    "net.ipv4.conf.default.accept_redirects" = 0;
    "net.ipv6.conf.all.accept_redirects" = 0;
    "net.ipv6.conf.default.accept_redirects" = 0;
    "net.ipv4.conf.all.send_redirects" = 0;
    "net.ipv4.conf.default.send_redirects" = 0;
    "net.ipv4.conf.all.accept_source_route" = 0;
    "net.ipv4.conf.default.accept_source_route" = 0;
    "net.ipv6.conf.all.accept_source_route" = 0;
    "net.ipv6.conf.default.accept_source_route" = 0;
    "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
    "net.ipv4.icmp_ignore_bogus_error_responses" = 1;
  };

  # ---------------------------------------------------------
  # LAN Discovery (Avahi / mDNS) & Desktop Integration
  # Resolves 'ghiffari-workstation.local' on local network
  # ---------------------------------------------------------
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # KDE Connect (clipboard sharing, notification sync, file transfer)
  programs.kdeconnect.enable = true;

  # ---------------------------------------------------------
  # Firewall Configuration
  # ---------------------------------------------------------
  networking.firewall = {
    enable = true;
    # Loose reverse-path filtering avoids dropping asymmetric VPN mesh traffic (Tailscale/NetBird)
    checkReversePath = "loose";
    # Common local dev web testing ports (accessible from home LAN)
    allowedTCPPorts = [
      3000
      5173
      8000
      8080
    ];
  };

  # ---------------------------------------------------------
  # Anti-DPI Service (SpoofDPI) & VPN Tools
  # Safe user-space DPI evasion on 127.0.0.1:8088
  # ---------------------------------------------------------
  environment.systemPackages = [
    pkgs.spoofdpi
    pkgs.openvpn
  ];

  # SpoofDPI service DINONAKTIFKAN 12 Des 2026 atas permintaan user
  # (makan ~107% CPU terus-menerus). Untuk mengaktifkan lagi, hapus baris
  # enable = false di bawah ini. Binary pkgs.spoofdpi tetap terinstall.
  systemd.services.spoofdpi.enable = false;
}
