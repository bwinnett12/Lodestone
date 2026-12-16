# Syncthing between Loom and Locomotive, over Tailscale only.
# Step 1: just the inbox (80-B), so files dropped on Loom are adopted on Locomotive.
{
  config,
  lib,
  ...
}: let
  host = lib.toLower config.networking.hostName;
  # Fill in after the first start (journalctl -u syncthing | grep "My ID").
  ids = {
    loom = "";
    locomotive = "";
  };
  addresses = {
    loom = "tcp://100.83.209.81:22000";
    locomotive = "tcp://100.106.125.87:22000";
  };
  inbox = {
    loom = "/home/tarobutter/Orchard/80_Data-management/80-B_inbox";
    locomotive = "/storage/Lilac/Orchard/80_Data-management/80-B_inbox";
  };
  others = lib.filter (d: d != host && ids.${d} != "") (lib.attrNames ids);
in {
  services.syncthing = {
    enable = true;
    overrideDevices = true; # this file is the whole truth about devices and folders
    overrideFolders = true;
    settings = {
      options = {
        # tailnet only: no public discovery, no relays, no usage reports
        globalAnnounceEnabled = false;
        localAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
        urAccepted = -1;
      };
      devices = lib.genAttrs others (d: {
        ids = {
          loom = "AM5A2IN-X3Y2BLS-DWADR3B-US7MKN2-BNFFUL6-Z4HWPD2-7SHVLKT-CMF6AAA";
          locomotive = "UV5YDJK-QCPVXXY-3H5DGIE-D7T3MDY-LTIR5S3-MV7UK4W-PM2FLYL-PFPFLQC";
        };
        addresses = [addresses.${d}];
      });
      folders = lib.mkIf (others != []) {
        "orchard-inbox" = {
          path = inbox.${host};
          devices = others;
          # Keep files removed by the other side (e.g. adopted on Locomotive) for 14 days.
          versioning = {
            type = "trashcan";
            params.cleanoutDays = "14";
          };
        };
      };
    };
  };

  networking.firewall.interfaces."tailscale0" = {
    allowedTCPPorts = [22000];
    allowedUDPPorts = [22000];
  };
}
