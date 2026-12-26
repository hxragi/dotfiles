{
  programs.ironbar = {
    enable = true;
    systemd = true;
    config = {
      position = "top";
      height = 28;
      start = [ { type = "workspaces"; } ];
      end = [
        { type = "tray"; }
        { type = "clock"; }
      ];
    };
  };
}
