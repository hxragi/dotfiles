{ config, ... }:
let
  inherit (config.meta) user;
in
{
  flake.modules.nixos.nh = {
    programs.nh = {
      enable = true;
      flake = "/home/${user}/.dotfiles";
    };
  };
}
