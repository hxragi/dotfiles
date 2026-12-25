let
  sources = import ./npins;
  system = "x86_64-linux";

  pkgs = import sources.nixpkgs {
    inherit system;
    config.allowUnfree = true;
    overlays = [
      (import sources.nix-cachyos-kernel).overlays.pinned
      (import (sources.helium + "/overlay.nix"))
    ];
  };

  inherit (pkgs) lib;

  customPackages = lib.packagesFromDirectoryRecursive {
    callPackage = lib.callPackageWith (pkgs // { inherit sources; });
    directory = ./packages;
  };

  palette = import ./modules/desktop/_palette.nix;

  wrappers = lib.packagesFromDirectoryRecursive {
    callPackage = lib.callPackageWith (
      pkgs
      // {
        inherit sources palette;
        wrapperModules = (import sources.nix-wrapper-modules { inherit pkgs; }).wrappers;
      }
    );
    directory = ./wrappers;
  };

  evalConfig = import (sources.nixpkgs + "/nixos/lib/eval-config.nix");

  shinoaConfig = evalConfig {
    inherit system;
    specialArgs = {
      inherit
        sources
        palette
        customPackages
        wrappers
        ;
      host = "shinoa";
      user = "hxragi";
    };
    modules = [
      {
        nixpkgs = {
          config.allowUnfree = true;
          overlays = [
            (import sources.nix-cachyos-kernel).overlays.pinned
            (import (sources.helium + "/overlay.nix"))
          ];
        };
      }
      ./host
      ./modules
    ];
  };
in
{
  nixos.shinoa = shinoaConfig;
  shinoa = shinoaConfig.config.system.build.toplevel;

  inherit customPackages wrappers;

  shell = pkgs.mkShellNoCC {
    packages = builtins.attrValues {
      inherit (pkgs)
        deadnix
        just
        nh
        nixd
        nixfmt
        npins
        nvfetcher
        sops
        statix
        ;
    };
  };
}
