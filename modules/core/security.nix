{ inputs, ... }: {
  flake-file.inputs.nix-mineral = {
    url = "github:nix-community/nix-mineral";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.nixos.security = { lib, ... }: {
    imports = [ inputs.nix-mineral.nixosModules.nix-mineral ];

    nix-mineral = {
      enable = true;
      preset = [ "compatibility" ];

      filesystems.normal = {
        "/home".enable = false;
        "/var".enable = false;
        "/var/log".enable = false;
        "/var/tmp".enable = false;
        "/tmp".enable = false;
      };
    };

    security = {
      sudo.enable = false;
      sudo-rs.enable = true;
      protectKernelImage = lib.mkForce true;
      lockKernelModules = lib.mkForce true;
      pam.services.su.forwardXAuth = lib.mkForce false;
    };

    boot.kernelModules = [
      "usb_storage"
      "uas"
      "sd_mod"
    ];
  };
}
