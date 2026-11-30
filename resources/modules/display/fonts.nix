{
  self,
  pkgs,
  inputs,
  lib,
  ...
}: {
  fonts.packages = with pkgs; [
    jetbrains-mono
    noto-fonts-cjk-sans
  ];

  fonts.fontconfig.defaultFonts = {
    sansSerif = ["Arvo"];
    serif = ["Arvo"];
    monospace = ["JetBrainsMono Nerd Font"];
  };
}
