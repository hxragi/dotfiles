{ lib, ... }: {
  flake-file.inputs = {
    nixpkgs.url = lib.mkForce "github:NixOS/nixpkgs/nixos-unstable";
    flake-file.url = "github:vic/flake-file";
    import-tree.url = lib.mkForce "github:vic/import-tree";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    private = {
      url = "git+ssh://git@github.com/hxragi/dotfiles-private.git";
      flake = false;
    };
  };
}
