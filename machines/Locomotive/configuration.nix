## machines/Locomotive/configuration.nix
{
  config,
  pkgs,
  lib,
  inputs,
  ...
}: {
  imports = [
    # <nixos-hardware/raspberry-pi/4>
  ];

  boot = {
    kernel.sysctl."net.ipv4.ip_forward" = 1;
    loader = {
      grub.enable = false;
      generic-extlinux-compatible.enable = true;
    };
    tmp.useTmpfs = true;
  };

  ## Stop writing logs and metadata on read
  fileSystems = {
    "/".options = ["noatime"]; # stop writing access-time metadata on every read
    "/var/log" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = ["size=100M" "mode=0755"];
    };
    "/var/log/journal" = {
      device = "/var/lib/journal";
      fsType = "none";
      options = ["bind"];
      depends = ["/var/log"];
    };
  };

  services.journald.storage = "volatile"; # systemd journal lives in RAM, never touches disk
  zramSwap.enable = true; # swap in compressed RAM instead of a disk-backed swapfile

  ## ~~~~~ -!!- ~~~~~ -!!- ~~~~~ -!!- ~~~~~ -!!- ~~~~~ -!!- ~~~~~ -!!- ~~~~~ ##
  ######## Network settings
  networking = {
    firewall = {
      allowedTCPPorts = [
        80
        53
        5900 # 5900 -x11vnc
        1984 # 1984 - go2rtc
        8555 # 8555 - go2rtc
        8554 # 8554 - go2rtc
      ];
      allowedUDPPorts = [
        53
        41641
        5900 # 5900 -x11vnc
        1984 # 1984 - go2rtc
      ];
      trustedInterfaces = ["tailscale0" "eth0"];
    };

    hostName = "Locomotive";

    interfaces.eth0 = {
      useDHCP = false;
      ipv4.addresses = [
        {
          address = "192.168.99.1";
          prefixLength = 24;
        }
      ];
    };

    nat = {
      enable = true;
      internalInterfaces = ["eth0"];
      externalInterface = "wlan0";
    };
  };

  environment.shellAliases = {
    wake-island = "wakeonlan 70:85:c2:50:d2:0a";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users = {
    groups.media = {
      gid = 995; # Pick a unique ID or let NixOS auto-assign
    };
  };

  #services.xserver.displayManager.lightdm.extraConfig = ''
  #  # Forces a fake layout even if nothing is plugged in
  #  xserver-command=X -nocursor
  #'';

  console.enable = false;
  environment.systemPackages = with pkgs; [
    libraspberrypi
    raspberrypi-eeprom
    podman
  ];

  # add pomona, mailroom, calibre, etc. here too as they need Tulip access

  #fileSystems."/storage/Tulip" = {
  #  device = "UUID=809C-FB5D";
  #  fsType = "exfat";
  #  options = [
  #    "defaults"
  #    "nofail"
  #    "x-systemd.automount"
  #    "x-systemd.device-timeout=5s"
  #    "gid=1000"
  #    "uid=1001"   # resolves tarobutter's real uid
  #    "umask=0002"
  #  ];
  #};
}
