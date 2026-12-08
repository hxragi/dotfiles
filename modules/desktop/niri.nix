{ inputs, ... }: {
  flake-file.inputs.niri = {
    url = "github:epireyn/niri-flake";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules = {
    nixos.niri = { config, lib, ... }: {
      imports = [ inputs.niri.nixosModules.niri ];

      config = lib.mkIf config.my.desktop.enable {
        nixpkgs.overlays = [ inputs.niri.overlays.niri ];
        programs.niri.enable = true;
        security.soteria.enable = true;
        systemd.user.services.niri-flake-polkit.enable = false;
      };
    };

    homeManager.niri = {
      imports = [ ./_niri/default.nix ];
    };
  };
}
