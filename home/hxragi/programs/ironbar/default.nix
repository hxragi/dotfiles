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

  # Prevent home-manager activation from failing when Ironbar isn't running yet (e.g. at boot).
  xdg.configFile."ironbar/config.json".onChange = lib.mkForce (
    lib.optionalString (config.programs.ironbar.package != null) ''
      if [ -S /tmp/ironbar-ipc.sock ]; then
        ${lib.getExe config.programs.ironbar.package} reload || true
      fi
    ''
  );
}
