{ ... }:

{
  services.openssh = {
    enable = true;
    ports = [ 22 ];
    # Intentionally closed on public/LAN interfaces; SSH is reachable via
    # trusted VPN mesh interfaces (NetBird wt0, Tailscale tailscale0).
    openFirewall = false;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitEmptyPasswords = false;
      AllowUsers = [ "ghiffari" "muse" ];
      AllowAgentForwarding = false;
      X11Forwarding = false;
      MaxAuthTries = 3;
      LoginGraceTime = 30;
      ClientAliveInterval = 300;
      ClientAliveCountMax = 2;
    };
  };

  # Brute-force protection for SSH
  services.fail2ban = {
    enable = true;
    maxretry = 5;
    bantime = "1h";
  };
}
