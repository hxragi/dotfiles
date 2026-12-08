{ inputs, ... }: {
  flake.modules.nixos.nix = { lib, pkgs, ... }: {
    nix = {
      package = pkgs.lix;

      channel.enable = false;
      registry = lib.mapAttrs (_: flake: { inherit flake; }) (
        lib.filterAttrs (_: lib.isType "flake") inputs
      );
      nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

      daemonCPUSchedPolicy = "idle";
      daemonIOSchedClass = "idle";

      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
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

        substituters = [
          "https://nix-community.cachix.org"
          "https://jakestanger.cachix.org"
          "https://catppuccin.cachix.org"
          "https://cache.lantian.pub/lantian"
        ];
        trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "jakestanger.cachix.org-1:VWJE7AWNe5/KOEvCQRxoE8UsI2Xs2nHULJ7TEjYm7mM="
          "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
          "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        ];

        narinfo-cache-negative-ttl = 300;
      };

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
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
  };
}
