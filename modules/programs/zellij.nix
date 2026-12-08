{
  flake.modules.homeManager.zellij = { lib, pkgs, ... }: {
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
        show_release_notes = false;
      };

      extraConfig = ''
        keybinds {
          unbind "Ctrl o"

          normal {
            bind "Ctrl a" { SwitchToMode "Tmux"; }
          }

          tmux {
            bind "Ctrl a" { Write 1; SwitchToMode "Normal"; }
            bind "Esc" { SwitchToMode "Normal"; }
          }

          shared_except "locked" {
            ${lib.concatMapStringsSep "\n" (n: ''
              bind "Alt ${toString n}" { GoToTab ${toString n}; SwitchToMode "Normal"; }
            '') (lib.range 1 9)}
          }
        }
      '';
    };

    xdg.dataFile."zellij/desktop_integration.json" = {
      force = true;
      text = builtins.toJSON {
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
    };
  };
}
