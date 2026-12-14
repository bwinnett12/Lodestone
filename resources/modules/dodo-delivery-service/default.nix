# resources/modules/dododeliveryservice/default.nix
{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    inputs.dodo-delivery-service.nixosModules.default
  ];

  services.dododeliveryservice = {
    enable = true;
    orchard = "/storage/Lilac/Orchard";
    device = "locomotive";
  };
}
