{ config, ... }:
let
  c = config.lib.stylix.colors;
in
{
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
    set -g tide_pwd_color_dirs ${c.base07}
    set -g tide_pwd_color_anchors ${c.base07}
    set -g tide_pwd_color_truncated_dirs ${c.base03}

    set -g tide_git_bg_color normal
    set -g tide_git_color_branch ${c.base0E}
    set -g tide_git_color_dirty ${c.base09}
    set -g tide_git_color_staged ${c.base0B}
    set -g tide_git_color_stash ${c.base0A}
    set -g tide_git_color_untracked ${c.base08}
    set -g tide_git_color_upstream ${c.base0C}
    set -g tide_git_color_conflicted ${c.base08}

    set -g tide_cmd_duration_bg_color normal
    set -g tide_cmd_duration_color ${c.base03}
    set -g tide_cmd_duration_decimals 0
    set -g tide_cmd_duration_icon ""
    set -g tide_cmd_duration_threshold 2000

    set -g tide_character_color ${c.base0B}
    set -g tide_character_color_failure ${c.base08}
    set -g tide_character_icon "❯"
    set -g tide_character_vi_icon_default "❯"
  '';
}
