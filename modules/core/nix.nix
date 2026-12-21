{ inputs, ... }: {
  flake.modules.nixos.nix = { lib, pkgs, ... }: {
    nix = {
      package = pkgs.symlinkJoin {
        name = "lix-with-git";
        inherit (pkgs.lix) pname version meta;
        paths = [ pkgs.lix ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/nix \
            --prefix PATH : ${lib.makeBinPath [ pkgs.gitMinimal ]}
        '';
      };

      channel.enable = false;
      registry = lib.mapAttrs (_: flake: { inherit flake; }) (
        lib.filterAttrs (name: flake: name != "self" && lib.isType "flake" flake) inputs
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

        extra-substituters = [
          "https://nix-community.cachix.org"
          "https://jakestanger.cachix.org"
          "https://cache.lantian.pub/lantian"
        ];
        extra-trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "jakestanger.cachix.org-1:VWJE7AWNe5/KOEvCQRxoE8UsI2Xs2nHULJ7TEjYm7mM="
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

      services.nix-daemon = {
        path = [ pkgs.gitMinimal ];
        serviceConfig.Slice = "nix-daemon.slice";
      };
    };
  };
}
