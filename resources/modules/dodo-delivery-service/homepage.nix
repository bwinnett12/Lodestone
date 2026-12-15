# resources/modules/dodo-delivery-service/home.nix
# nginx in front of dds. Listens on every interface; the firewall only lets
# Tailscale in, so it doesn't depend on the Tailscale address existing at boot.
{...}: {
  services.nginx = {
    enable = true;
    recommendedProxySettings = true; # Host, X-Real-IP, X-Forwarded-For/-Proto for you
    virtualHosts."platatoo.com" = {
      default = true;
      listen = [
        {
          addr = "0.0.0.0";
          port = 80;
        }
      ];
      locations."/" = {
        proxyPass = "http://127.0.0.1:8095";
        extraConfig = "client_max_body_size 64m;"; # room for uploads later
      };
    };
  };

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [80];
}
