{
  pkgs,
  sources,
  ...
}:
{
  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    channel.enable = false;
    nixPath = [ "nixpkgs=${sources.nixpkgs}" ];

    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";

    settings = {
      experimental-features = [
        "nix-command"
        "cgroups"
        "auto-allocate-uids"
      ];

      use-xdg-base-directories = true;
      use-cgroups = true;
      auto-allocate-uids = true;

      warn-dirty = false;
      builders-use-substitutes = true;

      auto-optimise-store = true;
      keep-derivations = false;
      keep-outputs = false;

      trusted-users = [
        "root"
        "@wheel"
      ];

      extra-substituters = [
        "https://nix-community.cachix.org"
        "https://jakestanger.cachix.org"
        "https://cache.lantian.pub/lantian"
        "https://cache.nixos-cuda.org"
      ];
      extra-trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "jakestanger.cachix.org-1:VWJE7AWNe5/KOEvCQRxoE8UsI2Xs2nHULJ7TEjYm7mM="
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      ];

      narinfo-cache-negative-ttl = 300;
    };
  };

  systemd = {
    slices."nix-daemon".sliceConfig = {
      MemoryHigh = "75%";
      CPUWeight = 20;
      IOWeight = 20;
      ManagedOOMMemoryPressure = "kill";
    };

    services.nix-daemon.serviceConfig.Slice = "nix-daemon.slice";
  };
}
