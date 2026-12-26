{
  lib,
  palette,
  pkgs,
  user,
  ...
}:
let
  c = lib.mapAttrs (_: v: "#${v}") palette.colors;
  font = palette.fonts.monospace;
  fontSize = palette.fonts.sizes.terminal - 1;
in
{
  users.users.${user}.maid.file.xdg_config = {
    "ironbar/config.json".text = builtins.toJSON {
      position = "top";
      height = 24;
      start = [ { type = "workspaces"; } ];
      end = [
        { type = "tray"; }
        { type = "clock"; }
      ];
    };

    "ironbar/style.css".text = ''
      @define-color bg ${c.base00};
      @define-color bg-alt ${c.base01};
      @define-color surface ${c.base02};
      @define-color muted ${c.base03};
      @define-color subtext ${c.base04};
      @define-color fg ${c.base05};
      @define-color accent ${c.base07};
      @define-color urgent ${c.base08};

      * {
        border: none;
        border-radius: 0;
        box-shadow: none;
        background-image: none;
        font-family: "${font}";
        font-size: ${toString fontSize}px;
      }

      window,
      #bar,
      .background {
        background-color: @bg;
        color: @fg;
      }

      box,
      button,
      label,
      image {
        background-color: transparent;
        color: @fg;
      }

      button {
        padding: 0 6px;
        margin: 0;
        outline: none;
      }

      button:hover {
        background-color: @bg-alt;
      }

      button:active {
        background-color: @surface;
      }

      button:focus,
      button:focus-visible,
      button:focus-within {
        outline: none;
      }

      .workspaces .item {
        min-width: 18px;
        padding: 0 5px;
        color: @muted;
        box-shadow: inset 0 -2px transparent;
      }

      .workspaces .item:hover {
        background-color: transparent;
        color: @fg;
        box-shadow: inset 0 -2px @surface;
      }

      .workspaces .item.visible {
        color: @subtext;
      }

      .workspaces .item.focused {
        color: @accent;
        box-shadow: inset 0 -2px @accent;
      }

      .workspaces .item.urgent {
        color: @urgent;
        box-shadow: inset 0 -2px @urgent;
      }

      .tray {
        margin-right: 8px;
      }

      .tray button {
        min-width: 18px;
        padding: 0 3px;
        border-radius: 4px;
      }

      .clock {
        padding: 0 2px;
        font-weight: bold;
      }

      .clock:hover {
        color: @accent;
      }

      popover,
      popover.menu {
        background-color: transparent;
        color: @fg;
      }

      popover > contents,
      popover contents,
      popover.menu > contents,
      popover.menu contents {
        background-color: @bg;
        color: @fg;
        padding: 2px;
        border: none;
        border-radius: 6px;
      }

      popover.menu button,
      popover.menu modelbutton {
        min-height: 0;
        padding: 2px 6px;
        margin: 0;
        border: none;
        border-radius: 4px;
      }

      popover.menu button:hover,
      popover.menu modelbutton:hover,
      popover.menu button:checked,
      popover.menu modelbutton:checked {
        background-color: @bg-alt;
        color: @accent;
      }

      popover.menu button:active,
      popover.menu modelbutton:active {
        background-color: @surface;
        color: @accent;
      }

      popover.menu button label,
      popover.menu modelbutton label {
        color: inherit;
      }

      popover.menu separator {
        min-height: 1px;
        margin: 4px 5px;
        background-color: @bg-alt;
      }

      popover arrow {
        background-color: @bg;
        border: none;
      }

      .popup-clock {
        background-color: @bg;
      }

      .popup-clock .calendar-clock {
        color: @accent;
        font-size: 1.4em;
        font-weight: bold;
      }

      calendar,
      calendar.view {
        padding: 8px;
        background-color: @bg;
        border-radius: 8px;
      }

      calendar header {
        padding: 2px;
      }

      calendar header button {
        min-width: 24px;
        min-height: 24px;
        padding: 0;
        color: @subtext;
        border-radius: 5px;
      }

      calendar header button:hover {
        background-color: @bg-alt;
        color: @accent;
      }

      calendar header button:active {
        background-color: @surface;
        color: @accent;
      }

      calendar header label {
        font-weight: bold;
      }

      calendar grid label {
        padding: 3px 5px;
        border-radius: 4px;
      }

      calendar grid label.day-name {
        color: @accent;
        font-weight: bold;
      }

      calendar grid label.week-number,
      calendar grid label.other-month {
        color: @muted;
      }

      calendar grid label.today,
      calendar grid label:selected {
        background-color: @accent;
        color: @bg;
        font-weight: bold;
      }

      tooltip {
        background-color: @bg;
        border: 1px solid @surface;
        border-radius: 6px;
      }

      tooltip label {
        padding: 4px 6px;
      }
    '';
  };

  systemd.user.services.ironbar = {
    description = "Ironbar status bar";
    after = [
      "graphical-session.target"
      "maid-activation.service"
    ];
    wants = [ "maid-activation.service" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    unitConfig.ConditionEnvironment = "WAYLAND_DISPLAY";

    serviceConfig = {
      Type = "simple";
      ExecStart = lib.getExe pkgs.ironbar;
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
