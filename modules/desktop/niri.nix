{ lib, wrappers, ... }:
{
  services.desktopManager.gnome.enable = lib.mkForce false;
  services.orca.enable = lib.mkForce false;
  i18n.inputMethod.enable = false;

  programs.niri = {
    enable = true;
    package = wrappers.niri;
  };
  security.soteria.enable = true;
  systemd.user.services.niri-flake-polkit.enable = false;
}
