{ inputs, ... }: {
  perSystem =
    { system, ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      packages.discord-phoenix = pkgs.callPackage ./_discord-phoenix/package.nix { };
    };

  flake.modules.homeManager.discord-phoenix = { pkgs, ... }: {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.discord-phoenix ];
  };
}
