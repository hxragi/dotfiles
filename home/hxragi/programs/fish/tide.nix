{
  config,
  lib,
  ...
}:
let
  inherit (config.my.theme) palette;
  hex = name: lib.removePrefix "#" palette.${name};
in
{
  # Set tide_* in shellInit so non-interactive `fish -c` prompt workers see them.
  programs.fish.shellInit = ''
    set -g tide_left_prompt_items pwd git character
    set -g tide_right_prompt_items cmd_duration

    set -g tide_prompt_add_newline_before false
    set -g tide_prompt_pad_items false
    set -g tide_prompt_transient_enabled true

    set -g tide_left_prompt_separator_diff_color " "
    set -g tide_left_prompt_separator_same_color " "
    set -g tide_left_prompt_prefix ""
    set -g tide_left_prompt_suffix ""
    set -g tide_right_prompt_prefix ""
    set -g tide_right_prompt_suffix ""

    set -g tide_pwd_bg_color normal
    set -g tide_pwd_color_dirs ${hex "lavender"}
    set -g tide_pwd_color_anchors ${hex "lavender"}
    set -g tide_pwd_color_truncated_dirs ${hex "overlay0"}

    set -g tide_git_bg_color normal
    set -g tide_git_color_branch ${hex "mauve"}
    set -g tide_git_color_dirty ${hex "peach"}
    set -g tide_git_color_staged ${hex "green"}
    set -g tide_git_color_stash ${hex "yellow"}
    set -g tide_git_color_untracked ${hex "red"}
    set -g tide_git_color_upstream ${hex "sky"}
    set -g tide_git_color_conflicted ${hex "red"}

    set -g tide_cmd_duration_bg_color normal
    set -g tide_cmd_duration_color ${hex "overlay0"}
    set -g tide_cmd_duration_decimals 0
    set -g tide_cmd_duration_icon ""
    set -g tide_cmd_duration_threshold 2000

    set -g tide_character_color ${hex "green"}
    set -g tide_character_color_failure ${hex "red"}
    set -g tide_character_icon "❯"
    set -g tide_character_vi_icon_default "❯"
  '';
}
