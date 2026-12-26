{
  lib,
  user,
  ...
}:
let
  home = "/home/${user}";
  hiddenApps = [
    "bottom"
    "fnott"
    "foot"
    "foot-server"
    "footclient"
    "kvantummanager"
    "nvim"
    "org.neovim.nvim"
    "qt5ct"
    "qt6ct"
    "tuned-gui"
    "winetricks"
  ];
in
{
  sops.secrets.ssh-private-key = {
    owner = user;
    mode = "0400";
    path = "${home}/.ssh/id_ed25519";
  };

  environment.sessionVariables = {
    EDITOR = "nvim";
    PAGER = "ov";

    HISTFILE = "$HOME/.local/state/bash/history";
    LESSHISTFILE = "$HOME/.local/state/lesshst";
    INPUTRC = "$HOME/.config/readline/inputrc";
    WGETRC = "$HOME/.config/wgetrc";

    CARGO_HOME = "$HOME/.local/share/cargo";
    RUSTUP_HOME = "$HOME/.local/share/rustup";
    CUDA_CACHE_PATH = "$HOME/.cache/nv";
    __GL_SHADER_DISK_CACHE_PATH = "$HOME/.cache/nv";
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=$HOME/.config/java";
  };

  users.users.${user}.maid.file = {
    xdg_config = {
      "user-dirs.dirs".text = ''
        XDG_DOWNLOAD_DIR="$HOME/downloads"
        XDG_DOCUMENTS_DIR="$HOME/documents"
        XDG_DESKTOP_DIR="$HOME/"
        XDG_MUSIC_DIR="$HOME/"
        XDG_PICTURES_DIR="$HOME/"
        XDG_PUBLICSHARE_DIR="$HOME/"
        XDG_TEMPLATES_DIR="$HOME/"
        XDG_VIDEOS_DIR="$HOME/"
      '';

      "mimeapps.list".text = ''
        [Default Applications]
        text/html=elaris.desktop
        application/xhtml+xml=elaris.desktop
        application/pdf=elaris.desktop
        image/svg+xml=elaris.desktop
        x-scheme-handler/http=elaris.desktop
        x-scheme-handler/https=elaris.desktop
        x-scheme-handler/ftp=elaris.desktop
      '';
    };

    xdg_data = lib.listToAttrs (
      map (name: {
        name = "applications/${name}.desktop";
        value.text = ''
          [Desktop Entry]
          Type=Application
          Name=${name}
          NoDisplay=true
        '';
      }) hiddenApps
    );
  };
}
