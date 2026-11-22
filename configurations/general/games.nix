## Gaming
# configurations/general/games.nix  (HM module)
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.profiles.gaming;

  # PokeMMO now ships a native Linux binary that updates itself in place.
  # NixOS can't run prebuilt binaries directly, so wrap it in an FHS env
  # (same idea as steam-run, built only from free packages).
  pokemmo = pkgs.buildFHSEnv {
    name = "pokemmo";
    targetPkgs = p:
      with p; [
        zlib # linked directly
        libGL
        vulkan-loader # loaded at runtime
        libx11
        libxext
        libxrandr
        libxcursor
        libxi
        libxxf86vm
        libxrender
        libxkbcommon
        wayland
        alsa-lib
        libpulseaudio
        openal
        freetype
        fontconfig
        gtk3
        glib
        gdk-pixbuf
        pango
        cairo
        atk
        dbus # LWJGL native file dialog (ROM picker)
        curl
        unzip # first-run bootstrap
        jdk21 # pokemmo_updater.jar is still Java
      ];
    runScript = pkgs.writeShellScript "pokemmo-run" ''
      dir="''${XDG_DATA_HOME:-$HOME/.local/share}/pokemmo"
      if [ ! -x "$dir/PokeMMO.sh" ]; then
        echo "PokeMMO not found in $dir, downloading client..."
        mkdir -p "$dir" && cd "$dir" || exit 1
        curl -fL -o client.zip https://dl.pokemmo.eu/download/PokeMMO-Client.zip \
          && unzip -o client.zip && rm client.zip && chmod +x PokeMMO.sh
      fi
      exec "$dir/PokeMMO.sh" "$@"
    '';
  };
in {
  options.profiles.gaming = {
    enable = lib.mkEnableOption "Gaming profile";
    pokemmo = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install PokeMMO";
    };
    runescape = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install Runescape through runelite";
    };
    steam = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install Steam";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages =
      lib.optionals cfg.runescape [pkgs.runelite pkgs.lutris pkgs.bolt-launcher]
      ++ lib.optionals cfg.pokemmo [pokemmo]
      ++ lib.optionals cfg.steam [pkgs.steam]
      ++ [
        pkgs.airshipper
        pkgs.protontricks
        pkgs.winetricks
      ];

    xdg.desktopEntries = lib.mkIf cfg.pokemmo {
      pokemmo = {
        name = "PokeMMO";
        exec = "pokemmo";
        icon = "${config.xdg.dataHome}/pokemmo/data/icons/128x128.png";
        categories = ["Game"];
        terminal = false;
      };
    };
  };
}
