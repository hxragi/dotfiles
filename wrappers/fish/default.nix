{
  lib,
  pkgs,
  wlib,
  ...
}:
{
  imports = [ wlib.wrapperModules.fish ];

  config = {
    shellAliases = {
      ls = "command lla -g --icons --sort-dirs-first --no-dotfiles";
      ll = "command lla -l --icons --sort-dirs-first --hide-group --no-dotfiles";
      la = "command lla -g -a --icons --sort-dirs-first";
      lla = "command lla -l -a --icons --sort-dirs-first --hide-group";
      tree = "command lla -t --icons --no-dotfiles";
      cat = "bat --style=plain";
      less = "ov";
      grep = "rg";
      find = "fd";
      du = "dua";
      df = "dysk";
      ps = "procs";
    };

    plugins = [
      pkgs.fishPlugins.tide
    ];

    suffixVar = [
      {
        name = "FISH_EXTRA_PACKAGES";
        data = [
          "PATH"
          ":"
          (lib.makeBinPath (
            with pkgs;
            [
              lla
              bat
              ov
              ripgrep
              fd
              dua
              dysk
              procs
              ouch
              zoxide
            ]
          ))
        ];
      }
    ];

    configFile.content = ''
      function take --description "Create directory and enter it"
        mkdir -p $argv[1]; and cd $argv[1]
      end

      function extract --description "Extract common archive formats"
        if test (count $argv) -eq 0
          echo "Usage: extract <archive_file>"
          return 1
        end

        for file in $argv
          if not test -f "$file"
            echo "extract: '$file' is not a valid file"
            continue
          end

          ouch decompress "$file"
        end
      end

      if status is-interactive
        set fish_greeting ""

        if test "$_tide_cfg_ver" != "5"
          if not set -q tide_cmd_duration_decimals
            source (functions --details _tide_sub_configure)
            _load_config lean
            _tide_finish
          end

          set -U tide_left_prompt_items pwd git character
          set -U tide_right_prompt_items cmd_duration

          set -U tide_prompt_add_newline_before false
          set -U tide_prompt_pad_items false
          set -U tide_prompt_transient_enabled true

          set -U tide_left_prompt_separator_diff_color " "
          set -U tide_left_prompt_separator_same_color " "
          set -U tide_left_prompt_prefix ""
          set -U tide_left_prompt_suffix ""
          set -U tide_right_prompt_prefix ""
          set -U tide_right_prompt_suffix ""

          set -U tide_pwd_bg_color normal
          set -U tide_pwd_color_dirs b4befe
          set -U tide_pwd_color_anchors b4befe
          set -U tide_pwd_color_truncated_dirs 6c7086

          set -U tide_git_bg_color normal
          set -U tide_git_color_branch cba6f7
          set -U tide_git_color_dirty fab387
          set -U tide_git_color_staged a6e3a1
          set -U tide_git_color_stash f9e2af
          set -U tide_git_color_untracked f38ba8
          set -U tide_git_color_upstream 89dceb
          set -U tide_git_color_conflicted f38ba8

          set -U tide_cmd_duration_bg_color normal
          set -U tide_cmd_duration_color 6c7086
          set -U tide_cmd_duration_decimals 0
          set -U tide_cmd_duration_icon ""
          set -U tide_cmd_duration_threshold 2000

          set -U tide_character_color a6e3a1
          set -U tide_character_color_failure f38ba8
          set -U tide_character_icon "❯"
          set -U tide_character_vi_icon_default "❯"

          set -U _tide_cfg_ver 5
        end
      end
    '';
  };
}
