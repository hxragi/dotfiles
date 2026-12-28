{ config, lib, ... }:
let
  cfg = config.nix.settings;
  hasFeature = feature: builtins.elem feature (cfg.experimental-features or [ ]);
in
{
  nix = {
    channel.enable = false;

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      trusted-users = [
        "root"
        "@wheel"
      ];

      # Store hygiene.
      auto-optimise-store = true;
      min-free = 1073741824; # 1 GiB
      max-free = 5368709120; # 5 GiB

      # Policy: do not trust flake-provided nixConfig.
      accept-flake-config = false;

      substituters = lib.mkForce [
        "https://cache.nixos.org/"
      ];
      trusted-public-keys = lib.mkForce [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ];
    };
  };

  assertions = [
    {
      assertion = hasFeature "nix-command" && hasFeature "flakes";
      message = "nix.settings.experimental-features must include nix-command and flakes";
    }
    {
      assertion = cfg.accept-flake-config == false;
      message = "nix.settings.accept-flake-config must be false (flake nixConfig is untrusted)";
    }
    {
      assertion =
        builtins.elem "@wheel" (cfg.trusted-users or [ ])
        || builtins.elem "root" (cfg.trusted-users or [ ]);
      message = "nix.settings.trusted-users must include root or @wheel";
    }
    {
      assertion = !(builtins.elem "*" (cfg.trusted-users or [ ]));
      message = "nix.settings.trusted-users must not include '*'";
    }
    {
      assertion = (cfg.substituters or [ ]) != [ ];
      message = "nix.settings.substituters must not be empty";
    }
    {
      assertion = (cfg.trusted-public-keys or [ ]) != [ ];
      message = "nix.settings.trusted-public-keys must not be empty";
    }
  ];
}
