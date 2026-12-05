{ config, lib, ... }:
let
  actions = config.lib.niri.actions;

  workspaceBinds = lib.mergeAttrsList (
    lib.concatMap (n: [
      {
        "Mod+${toString n}".action.focus-workspace = n;
      }
      {
        "Mod+Shift+${toString n}".action.move-column-to-workspace = n;
      }
    ]) (lib.range 1 9)
  );
in
{
  programs.niri.settings.binds = {
    "Mod+Return".action.spawn = "footclient";
    "Mod+C".action.spawn = "fuzzel";

    "Mod+Q" = {
      action = actions.close-window;
      repeat = false;
    };

    "Mod+L" = {
      action.spawn = [
        "loginctl"
        "lock-session"
      ];

      repeat = false;
    };

    "Mod+Left".action = actions.focus-column-left;
    "Mod+Down".action = actions.focus-window-down;
    "Mod+Up".action = actions.focus-window-up;
    "Mod+Right".action = actions.focus-column-right;

    "Mod+Ctrl+Left".action = actions.move-column-left;
    "Mod+Ctrl+Down".action = actions.move-window-down;
    "Mod+Ctrl+Up".action = actions.move-window-up;
    "Mod+Ctrl+Right".action = actions.move-column-right;

    "Mod+Shift+Left".action = actions.focus-monitor-left;
    "Mod+Shift+Down".action = actions.focus-monitor-down;
    "Mod+Shift+Up".action = actions.focus-monitor-up;
    "Mod+Shift+Right".action = actions.focus-monitor-right;

    "Mod+Shift+Ctrl+Left".action = actions.move-column-to-monitor-left;
    "Mod+Shift+Ctrl+Down".action = actions.move-column-to-monitor-down;
    "Mod+Shift+Ctrl+Up".action = actions.move-column-to-monitor-up;
    "Mod+Shift+Ctrl+Right".action = actions.move-column-to-monitor-right;

    "Mod+F".action = actions.maximize-column;
    "Mod+Shift+F".action = actions.fullscreen-window;

    "Mod+Ctrl+F".action = actions.expand-column-to-available-width;
    "Mod+Ctrl+C".action = actions.center-visible-columns;

    "Mod+Minus".action = actions.set-column-width "-10%";
    "Mod+Equal".action = actions.set-column-width "+10%";

    "Mod+Shift+Minus".action = actions.set-window-height "-10%";
    "Mod+Shift+Equal".action = actions.set-window-height "+10%";

    "Print".action.screenshot = { };
    "Ctrl+Print".action.screenshot-screen = { };
    "Alt+Print".action.screenshot-window = { };

    "Mod+Shift+E".action = actions.quit;
  }
  // workspaceBinds;
}
