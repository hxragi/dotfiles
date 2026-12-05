final: prev:
let
  stripMan =
    pkg:
    pkg.overrideAttrs (old: {
      meta = old.meta // {
        outputsToInstall = prev.lib.remove "man" (pkg.meta.outputsToInstall or [ "out" ]);
      };
    });
in
{
  battlenet = final.callPackage ../packages/battlenet.nix { };
  dota2-mod-manager = final.callPackage ../packages/dota2-mod-manager.nix { };
  superseedr = final.callPackage ../packages/superseedr.nix { };
  proton-cachyos = final.callPackage ../packages/proton-cachyos.nix { };

  eza = stripMan prev.eza;
  xdg-user-dirs = stripMan prev.xdg-user-dirs;
  xwayland-satellite = stripMan prev.xwayland-satellite;

  libsForQt5 = prev.libsForQt5.overrideScope (
    _qtFinal: _qtPrev: {
      qtstyleplugin-kvantum = final.emptyDirectory;
    }
  );
}
