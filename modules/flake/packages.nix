# Standalone flake packages exported as `.#<name>`.
{
  perSystem =
    { pkgs, ... }:
    {
      packages = {
        antigravity = pkgs.callPackage ../../packages/antigravity.nix { };
      };
    };
}
