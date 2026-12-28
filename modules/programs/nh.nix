{ config, ... }:
let
  inherit (config.meta) user;
in
{
  flake.modules.nixos.nh = {
    programs.nh = {
      enable = true;
      flake = "/home/${user}/.config/nixos";
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep 5 --keep-since 14d";
      };
    };
  };
}
