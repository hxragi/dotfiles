{ config, ... }:
{
  programs.vesktop = {
    settings = {
      minimizeToTray = true;
      discordBranch = "stable";
      arRPC = true;
    };

    vencord.settings = {
      plugins = {
        VolumeBooster.enabled = true;
        FakeNitro.enabled = true;
        ShowHiddenChannels.enabled = true;
      };
    };
  };

  # Vesktop rewrites these files at runtime, which otherwise collides with hm-bak on switch.
  home.file."${config.xdg.configHome}/vesktop/settings.json".force = true;
  home.file."${config.xdg.configHome}/vesktop/settings/settings.json".force = true;
}
