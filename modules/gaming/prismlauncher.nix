{ inputs, ... }: {
  flake-file.inputs.prismnix = {
    url = "github:qacow37/prismnix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.prismlauncher = {
    imports = [
      inputs.prismnix.homeModules.prismnix
      ./_prismlauncher/launcher.nix
      (import ./_prismlauncher/setsuna/default.nix { inherit inputs; })
    ];
  };
}
