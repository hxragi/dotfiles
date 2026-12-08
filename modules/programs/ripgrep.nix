{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages.ripgrep = inputs.nix-wrapper-modules.wrappers.ripgrep.wrap [
      { inherit pkgs; }
      { }
    ];
  };

  flake.modules.homeManager.ripgrep = { pkgs, ... }: {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.ripgrep ];
  };
}
