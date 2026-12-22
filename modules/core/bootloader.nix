{
  flake.modules.nixos.bootloader = _: {
    boot = {
      loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 5;
        };
        efi.canTouchEfiVariables = true;
      };

      bcache.enable = false;
      kexec.enable = false;
    };
  };
}
