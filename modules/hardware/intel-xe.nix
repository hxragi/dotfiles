{ pkgs, ... }:
{
  boot.kernelParams = [
    "i915.force_probe=!a7a8"
    "xe.force_probe=a7a8"
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = builtins.attrValues {
      inherit (pkgs)
        intel-media-driver
        vpl-gpu-rt
        ;
    };
  };

  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";
}
