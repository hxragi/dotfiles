{ pkgs, ... }:
{
  boot.kernelParams = [
    "i915.force_probe=!a7a8"
    "xe.force_probe=a7a8"
  ];

  hardware.graphics.extraPackages = [
    pkgs.intel-media-driver
    pkgs.vpl-gpu-rt
  ];

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };
}
