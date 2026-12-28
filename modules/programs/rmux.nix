{
  flake.modules.homeManager.rmux =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      c = config.my.theme.colors.withHashtag;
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

        # Theme (Material Design 3 / matugen)
        set -g status-position bottom
        set -g status-justify left
        set -g status-style "bg=${c.background},fg=${c.on_surface_variant}"
        set -g status-left-length 32
        set -g status-right-length 32

        set -g status-left ""
        set -g status-right "#[fg=${c.outline}]#{b:pane_current_path} #[fg=${c.surface_container_high}]│ #[fg=${c.on_surface}]%H:%M "

        set -g window-status-separator " "
        set -g window-status-format "#[bg=${c.surface_container},fg=${c.on_surface_variant}] #I #W "
        set -g window-status-current-format "#[bg=${c.surface_container_high},fg=${c.primary},bold] #I #W "

        set -g pane-border-style "fg=${c.surface_container_high}"
        set -g pane-active-border-style "fg=${c.primary}"

        set -g message-style "bg=${c.surface_container_high},fg=${c.on_surface}"
        set -g message-command-style "bg=${c.surface_container_high},fg=${c.primary}"
        set -g mode-style "bg=${c.surface_container_high},fg=${c.on_surface}"
      '';
    };
}
