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
  };
}
