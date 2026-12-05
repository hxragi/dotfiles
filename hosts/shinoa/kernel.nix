{ pkgs, ... }:
{
  boot = {
    kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;

    kernelModules = [ "ntsync" ];

    blacklistedKernelModules = [ "uvcvideo" ];
  };

  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";
  };
}
