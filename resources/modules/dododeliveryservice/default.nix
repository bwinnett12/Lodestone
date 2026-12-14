# resources/modules/mailroom/default.nix
{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    #inputs.dododeliveryservice.nixosModules.default
  ];

  services.dododeliveryservice = {
    enable = true;
    orchard = "/storage/Lilac/Orchard";
    device = "locomotive";
  };
  users.users.mailroom.extraGroups = ["storage"];
}
