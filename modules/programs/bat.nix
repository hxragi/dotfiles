{ inputs, ... }: {
  perSystem = { pkgs, ... }: {
    packages.bat = inputs.nix-wrapper-modules.wrappers.bat.wrap [
      { inherit pkgs; }
      { settings.style = "plain"; }
    ];
  };

  flake.modules.homeManager.bat = { pkgs, ... }: {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.bat ];
  };
}
