{ lib, ... }: {
  programs.zellij.extraConfig = ''
    keybinds {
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
}
