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
    libraries = ["/storage/Lilac/Media/Books"];
    port = 2111;
    openFirewall = false; # reach it over Tailscale instead
  };
}
