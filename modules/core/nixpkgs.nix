{
  flake.modules.nixos.nixpkgs = {
    nixpkgs = {
      config.allowUnfree = true;

      overlays = [
        (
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
            eza = stripMan prev.eza;
            xdg-user-dirs = stripMan prev.xdg-user-dirs;
            xwayland-satellite = stripMan prev.xwayland-satellite;

            libsForQt5 = prev.libsForQt5.overrideScope (
              _qtFinal: _qtPrev: { qtstyleplugin-kvantum = final.emptyDirectory; }
            );
          }
        )
      ];
    };
  };
}
