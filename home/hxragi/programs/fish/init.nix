{
  programs.fish.interactiveShellInit = ''
    set fish_greeting ""
  '';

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
    set -g tide_pwd_color_dirs b4befe
    set -g tide_pwd_color_anchors b4befe
    set -g tide_pwd_color_truncated_dirs 6c7086

    set -g tide_git_bg_color normal
    set -g tide_git_color_branch cba6f7
    set -g tide_git_color_dirty fab387
    set -g tide_git_color_staged a6e3a1
    set -g tide_git_color_stash f9e2af
    set -g tide_git_color_untracked f38ba8
    set -g tide_git_color_upstream 89dceb
    set -g tide_git_color_conflicted f38ba8

    set -g tide_cmd_duration_bg_color normal
    set -g tide_cmd_duration_color 6c7086
    set -g tide_cmd_duration_decimals 0
    set -g tide_cmd_duration_icon ""
    set -g tide_cmd_duration_threshold 2000

    set -g tide_character_color a6e3a1
    set -g tide_character_color_failure f38ba8
    set -g tide_character_icon "❯"
    set -g tide_character_vi_icon_default "❯"
  '';
}
