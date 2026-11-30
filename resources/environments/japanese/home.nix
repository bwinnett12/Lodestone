{lib, ...}: {
  dconf.settings."org/gnome/desktop/input-sources".sources = [
    (lib.hm.gvariant.mkTuple ["xkb" "us"])
    (lib.hm.gvariant.mkTuple ["ibus" "mozc-on"])
  ];
}
