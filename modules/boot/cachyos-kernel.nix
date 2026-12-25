{
  pkgs,
  ...
}:
{
  boot = {
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;
    kernelModules = [
      "af_packet"
      "ntsync"
    ];
    blacklistedKernelModules = [ "uvcvideo" ];
  };
}
