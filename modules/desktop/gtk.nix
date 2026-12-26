{
  palette,
  pkgs,
  user,
  ...
}:
{
  programs.dconf.enable = true;

  environment.systemPackages = [
    pkgs.adw-gtk3
    pkgs.bibata-cursors
    pkgs.libsForQt5.qtstyleplugin-kvantum
    pkgs.kdePackages.qtstyleplugin-kvantum
  ];

  users.users.${user}.maid.file.xdg_config = {
    "gtk-3.0/settings.ini".text = ''
      [Settings]
      gtk-theme-name=adw-gtk3-dark
      gtk-cursor-theme-name=${palette.cursor.name}
      gtk-cursor-theme-size=${toString palette.cursor.size}
      gtk-font-name=${palette.fonts.sansSerif} ${toString palette.fonts.sizes.applications}
      gtk-application-prefer-dark-theme=1
    '';

    "gtk-4.0/settings.ini".text = ''
      [Settings]
      gtk-theme-name=adw-gtk3-dark
      gtk-cursor-theme-name=${palette.cursor.name}
      gtk-cursor-theme-size=${toString palette.cursor.size}
      gtk-font-name=${palette.fonts.sansSerif} ${toString palette.fonts.sizes.applications}
      gtk-application-prefer-dark-theme=1
    '';

    "Kvantum/kvantum.kvconfig".text = ''
      [General]
      theme=base16-vague
    '';

    "qt5ct/qt5ct.conf".text = ''
      [Appearance]
      style=kvantum-dark
    '';

    "qt6ct/qt6ct.conf".text = ''
      [Appearance]
      style=kvantum-dark
    '';

    "mimeapps.list".text = ''
      [Default Applications]
      x-scheme-handler/http=helium.desktop
      x-scheme-handler/https=helium.desktop
      text/html=helium.desktop
    '';

    "user-dirs.conf".text = ''
      enabled=False
    '';

    "user-dirs.dirs".text = ''
      XDG_DESKTOP_DIR="$HOME/desktop"
      XDG_DOWNLOAD_DIR="$HOME/downloads"
      XDG_TEMPLATES_DIR="$HOME/templates"
      XDG_PUBLICSHARE_DIR="$HOME/public"
      XDG_DOCUMENTS_DIR="$HOME/documents"
      XDG_MUSIC_DIR="$HOME/music"
      XDG_PICTURES_DIR="$HOME/pictures"
      XDG_VIDEOS_DIR="$HOME/videos"
    '';
  };
}
