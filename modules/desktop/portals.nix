{ pkgs, ... }:
{
  xdg.portal = {
    enable = true;
    extraPortals = builtins.attrValues {
      inherit (pkgs)
        xdg-desktop-portal-gtk
        xdg-desktop-portal-gnome
        ;
    };
  };
}
