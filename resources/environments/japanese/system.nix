{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.ecosystem.environments.japanese;
in {
  options.ecosystem.environments.japanese.enable =
    lib.mkEnableOption "Japanese input (Mozc) and CJK fonts";

  config = lib.mkIf cfg.enable {
    i18n.inputMethod = {
      enable = true;
      type = "ibus";
      ibus.engines = with pkgs.ibus-engines; [mozc];
    };
    fonts.packages = with pkgs; [noto-fonts-cjk-sans];
    home-manager.sharedModules = [./home.nix];
  };
}
