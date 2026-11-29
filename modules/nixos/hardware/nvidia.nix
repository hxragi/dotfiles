{
  config,
  lib,
  ...
}:
let
  cfg = config.my.hardware.nvidia;
in
{
  options.my.hardware.nvidia.enable = lib.mkEnableOption "NVIDIA GPU support";

  config = lib.mkIf cfg.enable {
    hardware.nvidia = {
      open = true;
      modesetting.enable = true;
      powerManagement.enable = true;
    };

    boot.initrd.kernelModules = [
      "nvidia"
    ];

    services.xserver.videoDrivers = [
      "nvidia"
    ];
  };
}
