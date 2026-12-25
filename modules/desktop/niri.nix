{ sources, ... }:
{
  imports = [ (import sources.niri).nixosModules.niri ];

  programs.niri.enable = true;
  security.soteria.enable = true;
  systemd.user.services.niri-flake-polkit.enable = false;
}
