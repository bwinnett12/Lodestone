# resources/modules/dodo-delivery-service/default.nix
{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.dodo-delivery-service.nixosModules.default
    ./homepage.nix
  ];

  services.dodo-delivery-service = {
    enable = true;
    orchard = "/storage/Lilac/Orchard";
    device = "locomotive";
    links = {
      "Calibre" = "http://100.106.125.87:2111/";
      "Pi-hole" = "http://100.106.125.87:8080/admin/";
      "Cameras" = "http://100.106.125.87:8075/";
    };
  };
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [80 2111];
}
