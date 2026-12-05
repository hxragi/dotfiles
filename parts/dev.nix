{ inputs, ... }:
{
  imports = [
    inputs.flake-parts.flakeModules.partitions
  ];

  partitionedAttrs = {
    checks = "dev";
    devShells = "dev";
    formatter = "dev";
  };

  partitions.dev = {
    extraInputsFlake = ../dev;

    module =
      { inputs, ... }:
      {
        imports = [
          inputs.treefmt-nix.flakeModule
        ];

        perSystem =
          { pkgs, system, ... }:
          {
            _module.args.pkgs = import inputs.nixpkgs {
              inherit system;
              overlays = [ inputs.rust-overlay.overlays.default ];

              config = {
                allowUnfree = true;
                android_sdk.accept_license = true;
              };
            };

            treefmt = import ../treefmt.nix;

            devShells = import ../devShells {
              inherit pkgs;
            };

            checks.shinoa-eval = pkgs.writeText "shinoa-eval" (
              builtins.unsafeDiscardStringContext inputs.self.nixosConfigurations.shinoa.config.system.build.toplevel.drvPath
            );
          };
      };
  };
}
