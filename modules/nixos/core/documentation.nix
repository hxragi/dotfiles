{
  lib,
  pkgs,
  ...
}@args:
let
  prev-module = pkgs.path + /nixos/modules/config/system-path.nix;
  prev-system-path = (import prev-module args).config.system.path;

  man-eater =
    pkg:
    if !(lib.elem "man" (pkg.meta.outputsToInstall or [ ])) then
      pkg
    else
      pkg.overrideAttrs {
        meta = pkg.meta // {
          outputsToInstall = lib.remove "man" pkg.meta.outputsToInstall;
        };
      };
in
{
  documentation = {
    enable = false;
    man = {
      enable = false;
      cache.enable = false;
    };
    doc.enable = false;
    info.enable = false;
    nixos.enable = false;
  };

  system.path = lib.mkForce (
    prev-system-path.override (prev: {
      name = "system-path-no-man";
      paths = map man-eater prev.paths;
    })
  );
}
