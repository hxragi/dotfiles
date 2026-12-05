{
  config,
  lib,
  ...
}:
let
  cfg = config.my.laptop;
in
{
  options.my.laptop.enable = lib.mkEnableOption "Laptop power management";

  config = lib.mkIf cfg.enable {
    services.thermald.enable = true;

    services.power-profiles-daemon.enable = true;
  };
}
