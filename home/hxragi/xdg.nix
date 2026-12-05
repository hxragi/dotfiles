{ config, ... }:
let
  home = config.home.homeDirectory;
in
{
  xdg = {
    enable = true;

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
}
