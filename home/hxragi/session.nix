{ config, ... }:
let
  home = config.home.homeDirectory;
in
{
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
