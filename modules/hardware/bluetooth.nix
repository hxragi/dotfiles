{
  flake.modules.nixos.bluetooth =
    { config, lib, ... }:
    let
      cfg = config.my.hardware.bluetooth;
    in
    {
      options.my.hardware.bluetooth.enable = lib.mkEnableOption "Bluetooth support";

      config = lib.mkIf cfg.enable {
        hardware.bluetooth = {
          enable = true;
          powerOnBoot = true;
          settings.Policy.AutoEnable = lib.mkForce true;
        };
      };
    };
}
