# resources/modules/dododeliveryservice/default.nix
{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.dodo-delivery-service.nixosModules.default
  ];

  services.dodo-delivery-service = {
    enable = true;
    orchard = "/storage/Lilac/Orchard";
    device = "locomotive";
  };
}
