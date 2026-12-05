{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.niri.nixosModules.niri
  ];

  config = lib.mkIf config.my.desktop.enable {
    programs.niri.enable = true;
    security.soteria.enable = true;
    systemd.user.services.niri-flake-polkit.enable = false;
  };
}
