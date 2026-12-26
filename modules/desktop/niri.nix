{ lib, user, ... }:
{
  services.desktopManager.gnome.enable = lib.mkForce false;
  services.orca.enable = lib.mkForce false;
  i18n.inputMethod.enable = false;

  programs.niri.enable = true;
  security.soteria.enable = true;
  systemd.user.services.niri-flake-polkit.enable = false;

  users.users.${user}.maid.file.xdg_config."niri/config.kdl".source = ./_niri/config.kdl;
}
