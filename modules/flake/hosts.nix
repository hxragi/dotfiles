{
  inputs,
  lib,
  self,
  ...
}:
let
  localLib = import ../../lib { inherit lib; };
  rawHostMeta = localLib.readHostMetas ../../hosts;
  hostMeta = lib.mapAttrs localLib.validateHostMeta rawHostMeta;

  nixosConfigurations = lib.mapAttrs (
    name: meta:
    inputs.nixpkgs.lib.nixosSystem {
      inherit (meta) system;
      specialArgs = {
        inherit inputs self;
        hostMeta = meta;
      };
      modules = [
        (../../hosts + "/${name}")
      ];
    }
  ) hostMeta;
in
{
  flake = {
    inherit hostMeta nixosConfigurations;
  };
}
