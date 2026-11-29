{ config, lib, ... }:
let
  home = config.home.homeDirectory;
  hiddenApps = [
    "auto-cpufreq-gtk"
    "bottom"
    "dev.zellij.Zellij"
    "fnott"
    "foot-server"
    "footclient"
    "kvantummanager"
    "nvidia-settings"
    "nvim"
  ];
in
{
  xdg = {
    enable = true;

    desktopEntries = lib.genAttrs hiddenApps (name: {
      inherit name;
      noDisplay = true;
    });

    userDirs = {
      enable = true;
      createDirectories = true;

      download = "${home}/downloads";
      projects = "${home}/projects";
      documents = "${home}/documents";
      desktop = null;
      music = null;
      pictures = null;
      publicShare = null;
      templates = null;
      videos = null;
    };

    mimeApps = {
      enable = true;

      defaultApplications = {
        "text/html" = "helium.desktop";
        "application/xhtml+xml" = "helium.desktop";
        "application/pdf" = "helium.desktop";
        "image/svg+xml" = "helium.desktop";
        "x-scheme-handler/http" = "helium.desktop";
        "x-scheme-handler/https" = "helium.desktop";
        "x-scheme-handler/ftp" = "helium.desktop";
      };
    };
  };

  home.sessionVariables = {
    HISTFILE = "${config.xdg.stateHome}/bash/history";
    LESSHISTFILE = "${config.xdg.stateHome}/lesshst";
    INPUTRC = "${config.xdg.configHome}/readline/inputrc";
    WGETRC = "${config.xdg.configHome}/wgetrc";

    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    RUSTUP_HOME = "${config.xdg.dataHome}/rustup";
    CUDA_CACHE_PATH = "${config.xdg.cacheHome}/nv";
    __GL_SHADER_DISK_CACHE_PATH = "${config.xdg.cacheHome}/nv";
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${config.xdg.configHome}/java";
  };

  home.sessionPath = [
    "${home}/.local/bin"
    "${config.xdg.dataHome}/cargo/bin"
  ];
}
