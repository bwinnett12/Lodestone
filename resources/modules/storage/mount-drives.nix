# resources/modules/storage/mount-drives.nix
# Mounts every drive in drives.nix under /storage/<Name>.
# A host can keep chosen drives mounted at boot with:
#   storage.alwaysMounted = [ "Lilac" ];
{
  config,
  lib,
  pkgs,
  ...
}: let
  known = import ./drives.nix;
  always = config.storage.alwaysMounted;

  # drives.nix says how a drive is usually attached; a host may override it
  modeOf = name: drive:
    if lib.elem name always
    then "always"
    else drive.mode;

  fsOptions = fsType: mode:
    {
      exfat = ["uid=1500" "gid=1000" "umask=0002"];
      ext4 = [];
      btrfs = ["compress=zstd"];
    }.${
      fsType
    }
    ++ ["defaults" "nofail"]
    ++ lib.optionals (mode == "hotplug") ["x-systemd.automount" "x-systemd.device-timeout=5s"];

  mkFileSystem = name: drive: {
    device = "UUID=${drive.uuid}";
    fsType = drive.fsType;
    options = fsOptions drive.fsType (modeOf name drive);
  };

  # Drives where any member of `storage` group gets access at the mount root.
  # Only drives still listed in drives.nix get a fix-up unit.
  shared = lib.filter (n: known ? ${n}) [
    "Hydrangea"
    "Lilac"
    "Nettle"
    "Orchid"
    "Snapdragon"
    "Yarrow"
  ];

  hotplugDrives = lib.filterAttrs (name: d: modeOf name d == "hotplug") known;

  udevRules = lib.concatStringsSep "\n" (lib.mapAttrsToList (name: drive: ''
      ACTION=="add", ENV{ID_FS_UUID}=="${drive.uuid}", \
        RUN+="${pkgs.systemd}/bin/systemctl start storage-${name}.mount"
      ACTION=="remove", ENV{ID_FS_UUID}=="${drive.uuid}", \
        RUN+="${pkgs.systemd}/bin/systemctl stop storage-${name}.mount"
    '')
    hotplugDrives);

  mkSharedFixupUnit = name: {
    name = "storage-${name}-perms";
    value = {
      description = "Fix ownership/perms on /storage/${name}";
      after = ["storage-${name}.mount"];
      requires = ["storage-${name}.mount"];
      wantedBy = ["storage-${name}.mount"];
      serviceConfig.Type = "oneshot";
      script = ''
        ${pkgs.coreutils}/bin/chown root:storage /storage/${name}
        ${pkgs.coreutils}/bin/chmod 2775 /storage/${name}
        # New files and folders stay writable by the whole storage group
        # (calibre, dds, you). exFAT has no ACLs, hence `|| true`.
        ${pkgs.acl}/bin/setfacl -m g:storage:rwx -d -m g:storage:rwx /storage/${name} || true
      '';
    };
  };
in {
  options.storage.alwaysMounted = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    example = ["Lilac"];
    description = "Drives this host mounts at boot instead of on first use, whatever drives.nix says.";
  };

  config = {
    users.groups.storage.gid = 1000; # give the "shared group" a real name

    services.udev.extraRules = udevRules;

    fileSystems =
      lib.mapAttrs' (
        name: drive:
          lib.nameValuePair "/storage/${name}" (mkFileSystem name drive)
      )
      known;

    systemd.services = lib.listToAttrs (map mkSharedFixupUnit shared);
  };
}
