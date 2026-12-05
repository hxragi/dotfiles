{ inputs, ... }:
{
  flake.overlays.default = import ../overlays;

  perSystem =
    { pkgs, lib, ... }:
    let
      customPackages = lib.fix (
        self:
        lib.filesystem.packagesFromDirectoryRecursive {
          callPackage = pkgs.newScope self;
          directory = ../packages;
        }
      );
    in
    {
      packages = customPackages // {
        neovim = inputs.nix-wrapper-modules.wrappers.neovim.wrap [
          { inherit pkgs; }
          ../wrappers/neovim
        ];
      };
    };
}
