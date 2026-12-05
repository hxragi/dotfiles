{
  lib,
  pkgs,
  ...
}@args:
let
  prev-module = pkgs.path + /nixos/modules/config/system-path.nix;
  prev-system-path = (import prev-module args).config.system.path;

  excluded = [
    "bind"
    "cpio"
    "less"
    "libressl"
    "lvm2"
    "mtools"
    "nix-bash-completions"
    "nix-info"
    "sound-theme-freedesktop"
    "time"
  ];

  uutils = lib.setPrio (
    (pkgs.uutils-coreutils-noprefix.meta.priority or lib.meta.defaultPriority) + 3
  ) pkgs.uutils-coreutils-noprefix;

  man-eater =
    pkg:
    let
      p = if (lib.getName pkg) == "coreutils-full" then uutils else pkg;
    in
    if !(lib.elem "man" (p.meta.outputsToInstall or [ ])) then
      p
    else
      p.overrideAttrs {
        meta = p.meta // {
          outputsToInstall = lib.remove "man" p.meta.outputsToInstall;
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
      paths = map man-eater (lib.filter (p: !(lib.elem (lib.getName p) excluded)) prev.paths);
    })
  );
}
