# Disko layout for shinoa (NVMe 476.9G, GPT + ESP + btrfs subvols).
# Subvol layout: root, nix, persist, log, home, swap (per ARCHITECTURE.md).
# Mount options (verified against running shinoa btrfs mounts):
# - compress=zstd: transparent compression (btrfs default level 3); selected.
# - noatime: reduce needless writes on NVMe.
# - autodefrag: NOT selected (avoids extra write amplification/fragmentation on
#   NVMe SSD workloads; zstd + modern btrfs already chosen).
# - ssd/discard=async/space_cache=v2: left to btrfs autodetect/defaults.
# Swap fallback path: /swap/swapfile on a dedicated nocow subvolume (task 17
# will configure zramSwap + optional swapfile fallback).
_: {
  disko.devices = {
    disk.main = {
      type = "disk";
      device = "/dev/nvme0n1";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            priority = 1;
            name = "ESP";
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };

          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [ "-f" ];
              subvolumes = {
                "/@root" = {
                  mountpoint = "/";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
                "/@nix" = {
                  mountpoint = "/nix";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
                "/@persist" = {
                  mountpoint = "/persist";
                  mountOptions = [
                    "compress=zstd"
                    "noatime"
                  ];
                };
                "/@blank" = { };
              };
            };
          };
        };
      };
    };
  };
}
