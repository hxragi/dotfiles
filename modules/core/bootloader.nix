{
  flake.modules.nixos.bootloader = { lib, ... }: {
    boot = {
      loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 5;
        };
        efi.canTouchEfiVariables = true;
      };

      binfmt.emulatedSystems = lib.mkForce [ ];
      bcache.enable = false;
      kexec.enable = false;
    };
  };
}
