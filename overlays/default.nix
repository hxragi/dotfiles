final: _prev: {
  battlenet = final.callPackage ../packages/battlenet.nix { };
  dota2-mod-manager = final.callPackage ../packages/dota2-mod-manager.nix { };
  superseedr = final.callPackage ../packages/superseedr.nix { };
  proton-cachyos = final.callPackage ../packages/proton-cachyos.nix { };
}
