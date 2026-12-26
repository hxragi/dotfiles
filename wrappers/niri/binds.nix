{ lib, ... }:
let
  workspaceBinds = lib.mergeAttrsList (
    lib.concatMap (n: [
      { "Mod+${toString n}".focus-workspace = n; }
      { "Mod+Shift+${toString n}".move-column-to-workspace = n; }
    ]) (lib.range 1 9)
  );
in
{
  settings.binds = {
    "Mod+Return".spawn = "footclient";
    "Mod+C".spawn = "fuzzel";

    "Mod+Q" = _: {
      props.repeat = false;
      content.close-window = _: { };
    };

    "Mod+L" = _: {
      props.repeat = false;
      content.spawn = [
        "loginctl"
        "lock-session"
      ];
    };

    "Mod+Left".focus-column-left = _: { };
    "Mod+Down".focus-window-down = _: { };
    "Mod+Up".focus-window-up = _: { };
    "Mod+Right".focus-column-right = _: { };

    "Mod+Ctrl+Left".move-column-left = _: { };
    "Mod+Ctrl+Down".move-window-down = _: { };
    "Mod+Ctrl+Up".move-window-up = _: { };
    "Mod+Ctrl+Right".move-column-right = _: { };

    "Mod+Shift+Left".focus-monitor-left = _: { };
    "Mod+Shift+Down".focus-monitor-down = _: { };
    "Mod+Shift+Up".focus-monitor-up = _: { };
    "Mod+Shift+Right".focus-monitor-right = _: { };

    "Mod+Shift+Ctrl+Left".move-column-to-monitor-left = _: { };
    "Mod+Shift+Ctrl+Down".move-column-to-monitor-down = _: { };
    "Mod+Shift+Ctrl+Up".move-column-to-monitor-up = _: { };
    "Mod+Shift+Ctrl+Right".move-column-to-monitor-right = _: { };

    "Mod+F".maximize-column = _: { };
    "Mod+Shift+F".fullscreen-window = _: { };

    "Mod+Ctrl+F".expand-column-to-available-width = _: { };
    "Mod+Ctrl+C".center-visible-columns = _: { };

    "Mod+Minus".set-column-width = "-10%";
    "Mod+Equal".set-column-width = "+10%";

    "Mod+Shift+Minus".set-window-height = "-10%";
    "Mod+Shift+Equal".set-window-height = "+10%";

    "Print".screenshot = _: { };
    "Ctrl+Print".screenshot-screen = _: { };
    "Alt+Print".screenshot-window = _: { };

    "Mod+Shift+E".quit = _: { };
  }
  // workspaceBinds;
}
