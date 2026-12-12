# calibre-web.nix
{
  config,
  lib,
  ...
}: {
  services.calibre-web = {
    enable = lib.mkDefault false;
    user = "calibre"; # same user and group, so it can read the library
    group = "calibre";
    listen = {
      ip = "0.0.0.0";
      port = 8083;
    };
    options = {
      calibreLibrary = "/storage/Lilac/Media/Books";
      enableBookUploading = true;
      enableBookConversion = true;
    };
  };
}
