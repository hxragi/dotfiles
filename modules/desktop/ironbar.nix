{ inputs, ... }: {
  flake-file.inputs.ironbar = {
    url = "github:JakeStanger/ironbar";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.ironbar = { config, lib, ... }: {
    imports = [
      inputs.ironbar.homeManagerModules.default
      ./_ironbar/config.nix
      ./_ironbar/style.nix
    ];

    xdg.configFile."ironbar/config.json".onChange = lib.mkForce (
      lib.optionalString (config.programs.ironbar.package != null) ''
        if [ -S /tmp/ironbar-ipc.sock ]; then
          ${lib.getExe config.programs.ironbar.package} reload || true
        fi
      ''
    );

    systemd.user.services.ironbar.Unit.X-Restart-Triggers = [
      config.xdg.configFile."ironbar/config.json".source
      config.xdg.configFile."ironbar/style.css".source
    ];
  };
}
