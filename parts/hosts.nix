{ inputs, ... }:
let
  mkHost = import ../lib/mkHost.nix { inherit inputs; };
  shinoa = mkHost {
    host = "shinoa";
    user = "hxragi";
  };
in
{
  flake.nixosConfigurations = {
    inherit shinoa;
  };
}
