{
  flake.modules.nixos.trim = {
    services.fstrim.enable = true;
  };
}
