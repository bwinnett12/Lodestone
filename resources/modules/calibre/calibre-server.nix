# calibre-server.nix: on the machine that holds the library
{
  config,
  lib,
  ...
}: {
  services.calibre-server = {
    enable = lib.mkDefault false;
    user = "calibre";
    group = "calibre";
    libraries = ["/storage/Lilac/Orchard/51_information-sources/51-B_ebooks"];
    port = 2111;
    openFirewall = false; # reach it over Tailscale instead
  };
  systemd.services.calibre-server.unitConfig.RequiresMountsFor = ["/storage/Lilac"];
}
