{
  flake.modules.nixos.nvidia =
    { config, lib, ... }:
    let
      cfg = config.my.hardware.nvidia;
    in
    {
      options.my.hardware.nvidia.enable = lib.mkEnableOption "NVIDIA GPU support";

      config = lib.mkIf cfg.enable {
        hardware.nvidia = {
          open = true;
          modesetting.enable = true;
          powerManagement = {
            enable = true;
            finegrained = true;
          };
          nvidiaSettings = false;
        };

        boot.kernelModules = [ "nvidia" ];

        services.xserver.videoDrivers = [ "nvidia" ];

        environment.etc."nvidia/nvidia-application-profiles-rc.d/50-niri.json".text = builtins.toJSON {
          rules = [
            {
              pattern = {
                feature = "procname";
                matches = "niri";
              };
              profile = "LimitHeap";
            }
          ];
          profiles = [
            {
              name = "LimitHeap";
              settings = [
                {
                  key = "GLVidHeapReuseRatio";
                  value = 0;
                }
              ];
            }
          ];
        };
      };
    };
}
