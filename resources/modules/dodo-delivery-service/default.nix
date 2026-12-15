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
  };
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [80 2111];
}
