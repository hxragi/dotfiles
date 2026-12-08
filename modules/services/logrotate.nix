{
  flake.modules.nixos.logrotate = {
    services.logrotate.enable = false;
  };
}
