{ pkgs }:
pkgs.mkShell {
  packages = [
    pkgs.just
    pkgs.sops
    pkgs.nixd
    pkgs.nixfmt
    pkgs.lua-language-server
    pkgs.stylua
    pkgs.yaml-language-server
    pkgs.yamlfmt
  ];

  NIX_CONFIG = "experimental-features = nix-command flakes";
}
