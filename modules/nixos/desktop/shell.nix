# Interactive shell stack: Fish + Starship + Atuin.
# Keeps Atuin sync/update checks off and secrets filtering on by default,
# with history state stored under XDG_DATA_HOME/atuin.
{ pkgs, ... }:
let
  toml = pkgs.formats.toml { };
  atuinConfig = toml.generate "atuin-config.toml" {
    auto_sync = false;
    update_check = false;
    secrets_filter = true;
    store_failed = false;
    style = "compact";
  };
in
{
  programs.fish = {
    enable = true;
    useBabelfish = true;
    interactiveShellInit = ''
      set -g fish_greeting
      if command -q atuin
        atuin init fish | source
      end
    '';
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
    };
  };

  environment = {
    systemPackages = [ pkgs.atuin ];
    etc."xdg/atuin/config.toml".source = atuinConfig;
    sessionVariables.ATUIN_CONFIG_DIR = "/etc/xdg/atuin";
  };
}
