{
  flake.modules.homeManager.vesktop = { config, ... }: {
    programs.vesktop = {
      enable = true;

      settings = {
        minimizeToTray = true;
        discordBranch = "stable";
        arRPC = true;
      };

      vencord.settings.plugins = {
        VolumeBooster.enabled = true;
        FakeNitro.enabled = true;
        ShowHiddenChannels.enabled = true;
      };
    };

    home.file."${config.xdg.configHome}/vesktop/settings.json".force = true;
    home.file."${config.xdg.configHome}/vesktop/settings/settings.json".force = true;
    home.file."${config.xdg.configHome}/vesktop/state.json" = {
      text = builtins.toJSON { firstLaunch = false; };
      force = true;
    };
  };
}
