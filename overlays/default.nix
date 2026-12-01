final: _prev: {
  dota2-mod-manager = final.callPackage ../packages/dota2-mod-manager.nix { };
  superseedr = final.callPackage ../packages/superseedr.nix { };
  proton-cachyos = final.callPackage ../packages/proton-cachyos.nix { };
}
