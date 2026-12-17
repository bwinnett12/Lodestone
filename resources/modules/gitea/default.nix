#### Gitea
# resources/modules/gitea/default.nix
{
  config,
  pkgs,
  inputs,
  lib,
  ...
}: {
  services = {
    # Postgres for tracking
    postgresql = {
      enable = true;
      ensureDatabases = ["gitea"];
      ensureUsers = [
        {
          name = "gitea";
          ensureDBOwnership = true;
        }
        {name = "tarobutter";}
      ];
    };
    networking.firewall.interfaces.tailscale0.allowedTCPPorts = [2222];

    # Gitea configuration
    gitea = {
      enable = true;
      database = {
        type = "postgres";
        name = "gitea";
        user = "gitea";
        socket = "/run/postgresql";
      };
      settings.server = {
        HTTP_ADDR = "127.0.0.1";
        HTTP_PORT = 3030;
        DOMAIN = "git.platatoo.com";
        ROOT_URL = "http://git.platatoo.com/";

        # Gitea's own SSH server for git over SSH (Tailscale only, see firewall)
        START_SSH_SERVER = true;
        SSH_PORT = 2222; # the port shown in clone URLs
        SSH_LISTEN_PORT = 2222; # the port it listens on
        SSH_DOMAIN = "git.platatoo.com";
      };
    };

    ## Open on 3030
    nginx = {
      enable = true;
      virtualHosts.${config.services.gitea.settings.server.DOMAIN} = {
        listen = [
          {
            addr = "0.0.0.0";
            port = 80;
          }
        ];
        locations."/" = {
          proxyPass = "http://127.0.0.1:${toString config.services.gitea.settings.server.HTTP_PORT}";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
          '';
        };
      };
    };
  };
}
