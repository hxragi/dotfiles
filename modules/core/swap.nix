{
  flake.modules.nixos.swap = { lib, ... }: {
    zramSwap = {
      enable = true;
      memoryPercent = 100;
      algorithm = "zstd";
      priority = 100;
    };

    swapDevices = [ ];

    boot.kernel.sysctl = {
      "vm.page-cluster" = 0;
      "vm.vfs_cache_pressure" = 100;
      "vm.swappiness" = lib.mkForce 120;
      "vm.dirty_ratio" = 10;
      "vm.dirty_background_ratio" = 5;
    };
  };
}
