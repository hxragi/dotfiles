{
  flake.modules.homeManager.rmux =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      c = config.lib.stylix.colors.withHashtag;
    in
    {
      home.packages = [ pkgs.rmux ];

      xdg.configFile."rmux/rmux.conf".text = ''
        set -g prefix C-a
        unbind C-b
        bind C-a send-prefix

        set -g mouse on
        set -g mode-keys vi
        set -g history-limit 10000
        set -g base-index 1
        setw -g pane-base-index 1
        set -g renumber-windows on

        ${lib.concatMapStringsSep "\n" (n: "bind -n M-${toString n} select-window -t ${toString n}") (
          lib.range 1 9
        )}

        # Theme (Stylix)
        set -g status-position bottom
        set -g status-justify left
        set -g status-style "bg=${c.base00},fg=${c.base04}"
        set -g status-left-length 32
        set -g status-right-length 32

        set -g status-left ""
        set -g status-right "#[fg=${c.base03}]#{b:pane_current_path} #[fg=${c.base02}]│ #[fg=${c.base05}]%H:%M "

        set -g window-status-separator " "
        set -g window-status-format "#[bg=${c.base01},fg=${c.base04}] #I #W "
        set -g window-status-current-format "#[bg=${c.base02},fg=${c.base0D},bold] #I #W "

        set -g pane-border-style "fg=${c.base02}"
        set -g pane-active-border-style "fg=${c.base0D}"

        set -g message-style "bg=${c.base02},fg=${c.base05}"
        set -g message-command-style "bg=${c.base02},fg=${c.base0D}"
        set -g mode-style "bg=${c.base02},fg=${c.base05}"
      '';
    };
}
