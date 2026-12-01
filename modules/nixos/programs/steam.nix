{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.programs.steam;
in
{
  options.my.programs.steam.enable = lib.mkEnableOption "Steam";

  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;

      extraCompatPackages = [
        pkgs.proton-cachyos
      ];
    };
  };
}
