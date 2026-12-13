# resources/modules/plan9/default.nix
# Simply importing plan 9
{
  inputs,
  self,
  ...
}: {
  imports = [
    ./u9fs-client.nix
    ./u9fs-server.nix
  ];

  # ── Plan 9 permissions user ───────────────────────────────────────────────
  users = {
    users.u9fs = {
      isSystemUser = true;
      group = "u9fs";
      uid = 900;
      description = "u9fs 9P file server user";
      extraGroups = ["storage"];
    };
    groups.u9fs = {
      gid = 900;
    };
  };
}
