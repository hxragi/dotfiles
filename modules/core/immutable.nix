{
  flake.modules.nixos.immutable = {
    services.userborn.enable = true;

    system = {
      etc.overlay.enable = true;
      nixos-init.enable = true;
    };
  };
}
