{ config, inputs, ... }:
let
  inherit (config.meta) user;
in
{
  flake.modules.homeManager.user =
    { config, lib, ... }:
    let
      home = config.home.homeDirectory;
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
      imports = [ inputs.sops-nix.homeManagerModules.sops ];

      home = {
        username = user;
        homeDirectory = "/home/${user}";
        stateVersion = "26.05";

        sessionVariables = {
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

        sessionPath = [
          "${home}/.local/bin"
          "${config.xdg.dataHome}/cargo/bin"
        ];

        file.".dotfiles".source = config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/nixos";
      };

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

        desktopEntries = lib.genAttrs hiddenApps (name: {
          inherit name;
          noDisplay = true;
        });
      };

      sops = {
        defaultSopsFile = ../../secrets/secrets.yaml;
        age.keyFile = "/persist/home/${config.home.username}/.config/sops/age/keys.txt";

        secrets.ssh-private-key = {
          mode = "0400";
          path = "${config.home.homeDirectory}/.ssh/id_ed25519";
        };
      };
    };
}
