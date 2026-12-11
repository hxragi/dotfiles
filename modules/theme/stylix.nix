{ inputs, ... }: {
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules = {
    nixos.stylix = {
      imports = [
        inputs.stylix.nixosModules.stylix
        ./_stylix-common.nix
      ];
    };

    homeManager.stylix = {
      stylix.targets = {
        fnott.enable = false;
        hyprlock.enable = false;
        neovim.enable = false;
        obsidian.enable = true;
      };
    };
  };
}
