{ config, ... }:

{
  services.tailscale = {
    enable = true;
    # Preserve MagicDNS and the tailnet's public/split-DNS policy.
    # `set` changes only this preference; it does not log out or reset routes.
    extraSetFlags = [ "--accept-dns=true" ];
  };

  networking.firewall = {
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };
}
