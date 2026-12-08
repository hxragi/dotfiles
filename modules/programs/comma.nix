{ inputs, ... }: {
  flake-file.inputs.nix-index-database = {
    url = "github:nix-community/nix-index-database";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules = {
    nixos.comma = {
      programs.command-not-found.enable = false;
    };

    homeManager.comma = {
      imports = [ inputs.nix-index-database.homeModules.nix-index ];

      programs.nix-index-database.comma.enable = true;

      programs.nix-index = {
        enable = true;
        enableFishIntegration = false;
      };
    };
  };
}
