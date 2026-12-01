{ config, lib, ... }:
let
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
  programs.niri.settings.binds =
    with config.lib.niri.actions;
    {
      "Mod+Return".action.spawn = "footclient";
      "Mod+C".action.spawn = "fuzzel";

      "Mod+Q" = {
        action = close-window;
        repeat = false;
      };

      "Mod+L" = {
        action.spawn = [
          "loginctl"
          "lock-session"
        ];

        repeat = false;
      };

      "Mod+Left".action = focus-column-left;
      "Mod+Down".action = focus-window-down;
      "Mod+Up".action = focus-window-up;
      "Mod+Right".action = focus-column-right;

      "Mod+Ctrl+Left".action = move-column-left;
      "Mod+Ctrl+Down".action = move-window-down;
      "Mod+Ctrl+Up".action = move-window-up;
      "Mod+Ctrl+Right".action = move-column-right;

      "Mod+Shift+Left".action = focus-monitor-left;
      "Mod+Shift+Down".action = focus-monitor-down;
      "Mod+Shift+Up".action = focus-monitor-up;
      "Mod+Shift+Right".action = focus-monitor-right;

      "Mod+Shift+Ctrl+Left".action = move-column-to-monitor-left;
      "Mod+Shift+Ctrl+Down".action = move-column-to-monitor-down;
      "Mod+Shift+Ctrl+Up".action = move-column-to-monitor-up;
      "Mod+Shift+Ctrl+Right".action = move-column-to-monitor-right;

      "Mod+F".action = maximize-column;
      "Mod+Shift+F".action = fullscreen-window;

      "Mod+Ctrl+F".action = expand-column-to-available-width;
      "Mod+Ctrl+C".action = center-visible-columns;

      "Mod+Minus".action = set-column-width "-10%";
      "Mod+Equal".action = set-column-width "+10%";

      "Mod+Shift+Minus".action = set-window-height "-10%";
      "Mod+Shift+Equal".action = set-window-height "+10%";

      "Print".action.screenshot = { };
      "Ctrl+Print".action.screenshot-screen = { };
      "Alt+Print".action.screenshot-window = { };

      "Mod+Shift+E".action = quit;
    }
    // workspaceBinds;
}
