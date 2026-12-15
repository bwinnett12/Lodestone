### resources/modules/pihole/default.nix
### Pi-hole
### https://wiki.nixos.org/wiki/Pi-Hole
{
  config,
  pkgs,
  inputs,
  ...
}: {
  # Pi-hole configuration
  services.pihole-ftl = {
    enable = true;

    openFirewallDNS = true; # so other devices on your network can query it
    openFirewallWebserver = true; # for the admin UI

    settings = {
      # See <https://docs.pi-hole.net/ftldns/configfile/>

      # External DNS Servers quad9 and cloudflare
      dns.upstreams = ["9.9.9.9" "1.1.1.1"];

      # Optionally resolve local hosts (domain is optional)
      # dns.hosts = [ "pihole.platatoo.com" ];  ## TODO -- Is this updated for Locomotive if declared as
      dns.hosts = [
        "100.106.125.87 platatoo.com"
        "100.106.125.87 git.platatoo.com"
        "100.106.125.87 anki.platatoo.com"
      ];
    };

    #lists = [    # Lists can be added via URL
    #  {
    #    url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/adblock/pro.txt";
    #    type = "block";
    #    enabled = true;
    #   description = "hagezi blocklist";
    #  }
    #];
  };

  services.pihole-web = {
    enable = true;
    ports = ["8080"]; # admin page: http://100.106.125.87:8080/admin
  };
}
