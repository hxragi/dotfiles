{ pkgs }:
let
  shells = pkgs.lib.genAttrs [
    "dotfiles"
    "rust"
    "java"
    "python"
    "solidity"
    "pentest"
  ] (name: import ./${name}.nix { inherit pkgs; });
in
shells
// {
  default = shells.dotfiles;
}
