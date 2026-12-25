{ ... }:
{
  system = {
    etc.overlay = {
      enable = true;
      mutable = false;
    };
    nixos-init.enable = true;
  };
}
