{ inputs, ... }: {
  flake-file.inputs.ironbar = {
    url = "github:JakeStanger/ironbar";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.ironbar = { config, ... }: {
    imports = [
      inputs.ironbar.homeManagerModules.default
      ./_ironbar/config.nix
      ./_ironbar/style.nix
    ];

    systemd.user.services.ironbar.Unit.X-Restart-Triggers = [
      config.xdg.configFile."ironbar/config.json".source
      config.xdg.configFile."ironbar/style.css".source
    ];
  };
}
