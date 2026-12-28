{ lib, ... }:
let
  inherit (import ../../overlays) overlayGroups;
in
{
  flake = {
    inherit overlayGroups;

    overlays.default = lib.composeManyExtensions (
      overlayGroups.common ++ overlayGroups.desktop ++ overlayGroups.dev
    );
  };
}
