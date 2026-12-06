{
  config,
  lib,
  user,
  ...
}:
let
  policies = config.home-manager.users.${user}.programs.helium.policies or { };
in
{
  environment.etc = lib.optionalAttrs (policies != { }) {
    "chromium/policies/managed/helium-nixos.json".text = builtins.toJSON policies;
    "helium/policies/managed/helium-nixos.json".text = builtins.toJSON policies;
  };
}
