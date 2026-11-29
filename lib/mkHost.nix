{ inputs }:
{
  host,
  user ? "hxragi",
  system ? "x86_64-linux",
  extraModules ? [ ],
  extraSpecialArgs ? { },
}:
let
  inherit (inputs)
    nixpkgs
    home-manager
    disko
    impermanence
    sops-nix
    catppuccin
    niri
    nur
    helium
    obsidian-extensions
    ironbar
    nix-cachyos-kernel
    ;
in
nixpkgs.lib.nixosSystem {
  inherit system;

  specialArgs = {
    inherit inputs host user;
  }
  // extraSpecialArgs;

  modules = [
    (inputs.import-tree ../modules/nixos)
    ../hosts/${host}
    (nixpkgs.lib.optionalAttrs (builtins.pathExists "${inputs.private}/hosts/${host}.nix") {
      imports = [ "${inputs.private}/hosts/${host}.nix" ];
    })

    disko.nixosModules.disko
    impermanence.nixosModules.impermanence
    sops-nix.nixosModules.sops
    home-manager.nixosModules.home-manager

    {
      networking.hostName = nixpkgs.lib.mkDefault host;

      nixpkgs.overlays = [
        niri.overlays.niri
        nur.overlays.default
        helium.overlays.default
        obsidian-extensions.overlays.default
        nix-cachyos-kernel.overlays.pinned
        (import ../overlays)
      ];

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "hm-bak";

        extraSpecialArgs = {
          inherit
            inputs
            catppuccin
            ironbar
            host
            user
            ;
        }
        // extraSpecialArgs;

        users.${user} = import ../home/${user};
        sharedModules = nixpkgs.lib.optional (builtins.pathExists "${inputs.private}/home/${user}.nix") "${inputs.private}/home/${user}.nix";
      };
    }
  ]
  ++ extraModules;
}
