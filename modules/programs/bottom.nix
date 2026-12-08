{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages.bottom = inputs.nix-wrapper-modules.wrappers.bottom.wrap [
      { inherit pkgs; }
      { }
    ];
  };

  flake.modules.homeManager.bottom = { pkgs, ... }: {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.bottom ];
  };
}
