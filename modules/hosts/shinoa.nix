{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.meta) user;
  hmModules = lib.attrValues config.flake.modules.homeManager;
  host = "shinoa";
in
{
  flake-file.inputs = {
    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-facter-modules.url = "github:numtide/nixos-facter-modules";
    preservation.url = "github:nix-community/preservation";
  };

  flake.nixosConfigurations.${host} = inputs.nixpkgs.lib.nixosSystem {
    modules =
      (lib.attrValues config.flake.modules.nixos)
      ++ [
        { nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux"; }
        inputs.disko.nixosModules.disko
        inputs.preservation.nixosModules.preservation
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.home-manager
        inputs.nixos-facter-modules.nixosModules.facter

        ./_shinoa/fifine.nix
        { facter.reportPath = ./_shinoa/facter.json; }
        (import ./_shinoa/preservation.nix { inherit user; })

        ({ config, pkgs, ... }: {
          networking = {
            hostName = lib.mkDefault host;
            useNetworkd = true;
            useDHCP = lib.mkForce false;
          };

          systemd.network = {
            enable = true;
            wait-online.enable = false;

            networks."10-wired" = {
              matchConfig.Name = "en*";
              DHCP = "yes";
            };
          };

          nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];

          boot = {
            kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest-x86_64-v3;
            kernelModules = [
              "af_packet"
              "ntsync"
            ];
            blacklistedKernelModules = [ "uvcvideo" ];
            kernelParams = [
              "i915.force_probe=!a7a8"
              "xe.force_probe=a7a8"
            ];
          };

          services = {
            scx-loader = {
              enable = true;
              config.default_sched = "scx_lavd";
            };

            btrfs.autoScrub = {
              enable = true;
              interval = "monthly";
              fileSystems = [ "/" ];
            };
          };

          systemd.tmpfiles.settings."10-persist" = {
            "/persist/swap" = {
              d = {
                user = "root";
                group = "root";
                mode = "0700";
              };
              h.argument = "+C";
            };
            "/persist/torrents" = {
              d = {
                inherit user;
                group = "users";
                mode = "0755";
              };
              h.argument = "+C";
            };
            "/persist/steam/shadercache" = {
              d = {
                inherit user;
                group = "users";
                mode = "0755";
              };
              h.argument = "+C";
            };
            "/persist/steam/compatdata" = {
              d = {
                inherit user;
                group = "users";
                mode = "0755";
              };
              h.argument = "+C";
            };
            "/persist/vms" = {
              d = {
                inherit user;
                group = "users";
                mode = "0755";
              };
              h.argument = "+C";
            };
          };

          hardware.graphics.extraPackages = [
            pkgs.intel-media-driver
            pkgs.vpl-gpu-rt
          ];

          environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

          my = {
            desktop.enable = true;
            hardware = {
              audio.enable = true;
              bluetooth.enable = true;
              nvidia.enable = true;
            };
            laptop.enable = true;
            programs = {
              battlenet.enable = true;
              localsend.enable = true;
              steam.enable = true;
            };
            services.tailscale.enable = false;
            virtualisation.podman.enable = true;
          };

          hardware.nvidia.prime = {
            offload = {
              enable = true;
              enableOffloadCmd = true;
            };

            intelBusId = "PCI:0@0:2:0";
            nvidiaBusId = "PCI:1@0:0:0";
          };

          time.timeZone = "Europe/Moscow";
          i18n = {
            defaultLocale = "en_US.UTF-8";
            supportedLocales = [
              "en_US.UTF-8/UTF-8"
              "ru_RU.UTF-8/UTF-8"
            ];
          };

          sops = {
            defaultSopsFile = ../../secrets/secrets.yaml;
            age.keyFile = "/persist/var/lib/sops-nix/key.txt";
            secrets."${user}-password".neededForUsers = true;
          };

          users = {
            mutableUsers = false;
            manageLingering = false;

            users.${user} = {
              isNormalUser = true;

              extraGroups = [
                "wheel"
                "podman"
                "audio"
              ];

              shell = pkgs.fish;
              hashedPasswordFile = config.sops.secrets."${user}-password".path;
            };
          };

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "hm-bak";

            users.${user}.imports = hmModules;
            sharedModules = lib.optional (builtins.pathExists "${inputs.private}/home/${user}.nix") "${inputs.private}/home/${user}.nix";
          };

          system.stateVersion = "26.05";
          topology.self.interfaces.enp64s0 = { };
        })
      ]
      ++ lib.optional (builtins.pathExists "${inputs.private}/hosts/${host}.nix") "${inputs.private}/hosts/${host}.nix";
  };

  perSystem = { pkgs, ... }: {
    checks.shinoa-eval = pkgs.writeText "shinoa-eval" (
      builtins.unsafeDiscardStringContext
        inputs.self.nixosConfigurations.${host}.config.system.build.toplevel.drvPath
    );
  };

  flake.homeConfigurations.${user} = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
      overlays = [
        inputs.helium.overlays.default
        inputs.niri.overlays.niri
      ];
    };

    modules =
      hmModules
      ++ [
        inputs.stylix.homeModules.stylix
        inputs.niri.homeModules.config
        ../theme/_stylix-common.nix
      ]
      ++ lib.optional (builtins.pathExists "${inputs.private}/home/${user}.nix") "${inputs.private}/home/${user}.nix";
  };
}
