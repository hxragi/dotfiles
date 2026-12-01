{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.programs.battlenet;
in
{
  options.my.programs.battlenet.enable = lib.mkEnableOption "Battle.net";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.battlenet
      pkgs.umu-launcher
      pkgs.winetricks
    ];
  };
}
