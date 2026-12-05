{ pkgs, ... }:
{
  programs.zellij = {
    enable = true;
    package = pkgs.symlinkJoin {
      inherit (pkgs.zellij) pname version meta;
      name = "zellij-${pkgs.zellij.version}";
      paths = [ pkgs.zellij ];
      postBuild = ''
        rm -rf $out/bin/zellij-terminal $out/share/applications $out/share/metainfo $out/share/icons
      '';
    };
    enableFishIntegration = false;

    settings = {
      default_layout = "compact";
      pane_frames = false;
      mouse_mode = true;
      copy_on_select = true;
      scrollback_editor = "nvim";
      session_serialization = true;
      serialize_pane_viewport = true;
      scrollback_lines_to_serialize = 10000;
      show_startup_tips = false;
    };
  };

  xdg.dataFile."zellij/desktop_integration.json".text = builtins.toJSON {
    launcher = null;
    icons = [ ];
    binary_copy = null;
    windows = {
      start_menu = null;
      explorer_item = false;
      jump_list = false;
      added_to_path = null;
    };
    repair = {
      declined = [ ];
      never = false;
    };
    flags = [
      "WizardDismissed"
      "SetupNeverShow"
    ];
    missing_services = [ ];
  };
}
