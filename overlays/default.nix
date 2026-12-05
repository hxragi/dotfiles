final: prev:
let
  stripMan =
    pkg:
    pkg.overrideAttrs (old: {
      meta = old.meta // {
        outputsToInstall = prev.lib.remove "man" (pkg.meta.outputsToInstall or [ "out" ]);
      };
    });
  customPackages = prev.lib.filesystem.packagesFromDirectoryRecursive {
    # final.callPackage lets custom packages depend on each other (e.g. battlenet -> proton-cachyos).
    inherit (final) callPackage;
    directory = ../packages;
  };
in
customPackages
// {
  eza = stripMan prev.eza;
  xdg-user-dirs = stripMan prev.xdg-user-dirs;
  xwayland-satellite = stripMan prev.xwayland-satellite;

  # Only Qt6 Kvantum is used; stub Qt5 plugin to avoid pulling in Qt5 dependencies.
  libsForQt5 = prev.libsForQt5.overrideScope (
    _qtFinal: _qtPrev: {
      qtstyleplugin-kvantum = final.emptyDirectory;
    }
  );
}
