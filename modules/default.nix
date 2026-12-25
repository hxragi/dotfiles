{ lib, ... }:
{
  imports = lib.pipe ./. [
    lib.filesystem.listFilesRecursive
    (builtins.filter (
      path:
      let
        rel = lib.removePrefix (toString ./.) (toString path);
        parts = lib.splitString "/" (lib.removePrefix "/" rel);
        isHidden = builtins.any (lib.hasPrefix "_") parts;
      in
      lib.hasSuffix ".nix" (toString path) && baseNameOf path != "default.nix" && !isHidden
    ))
  ];
}
