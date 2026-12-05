{ lib, ... }:
let
  hiddenApps = [
    "bottom"
    "fnott"
    "foot"
    "foot-server"
    "footclient"
    "kvantummanager"
    "nvim"
    "winetricks"
  ];
in
{
  xdg.desktopEntries = lib.genAttrs hiddenApps (name: {
    inherit name;
    noDisplay = true;
  });
}
