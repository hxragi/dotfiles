{ inputs, ... }: {
  flake-file.inputs.srvos = {
    url = "github:nix-community/srvos";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.srvos = { lib, ... }: {
    imports = [
      inputs.srvos.nixosModules.common
      inputs.srvos.nixosModules.mixins-terminfo
      inputs.srvos.nixosModules.mixins-systemd-boot
    ];

    boot.loader.systemd-boot.configurationLimit = lib.mkForce 5;

    services.openssh.enable = lib.mkDefault false;
  };
}
