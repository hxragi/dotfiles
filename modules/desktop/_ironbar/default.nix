{
  inputs,
  lib,
  config,
  ...
}:
{
  imports = [
    inputs.ironbar.homeManagerModules.default
    ./config.nix
    ./style.nix
  ];

  xdg.configFile."ironbar/config.json".onChange = lib.mkForce (
    lib.optionalString (config.programs.ironbar.package != null) ''
      if [ -S /tmp/ironbar-ipc.sock ]; then
        ${lib.getExe config.programs.ironbar.package} reload || true
      fi
    ''
  );
}
