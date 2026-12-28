# Core CLI search/preview/list defaults: ripgrep, bat, fd, fzf, eza.
# eza is the sole `ls` replacement (no `lsd` overlap).
# theme.yml is derived strictly from the SSoT `config.theme.palette`.
{
  config,
  pkgs,
  ...
}:
let
  p = config.theme.palette;
  yamlFormat = pkgs.formats.yaml { };
in
{
  environment = {
    systemPackages = with pkgs; [
      ripgrep
      bat
      fd
      fzf
      eza
    ];

    etc = {
      "xdg/ripgrep/config".text = ''
        --smart-case
        --hidden
        --glob=!.git
      '';

      "xdg/bat/config".text = ''
        --style=plain
        --paging=auto
      '';

      "xdg/fd/ignore".text = ''
        .git
      '';

      "xdg/eza/theme.yml".source = yamlFormat.generate "eza-theme.yml" {
        colourful = true;
        filekinds = {
          normal.foreground = p.base05;
          directory.foreground = p.base0D;
          symlink.foreground = p.base0C;
          pipe.foreground = p.base09;
          block_device.foreground = p.base09;
          char_device.foreground = p.base09;
          socket.foreground = p.base0E;
          special.foreground = p.base0E;
          executable.foreground = p.base0B;
          mount_point.foreground = p.base0A;
        };
        perms = {
          user_read.foreground = p.base05;
          user_write.foreground = p.base0A;
          user_execute_file.foreground = p.base0B;
          user_execute_other.foreground = p.base0B;
          group_read.foreground = p.base04;
          group_write.foreground = p.base09;
          group_execute.foreground = p.base0B;
          other_read.foreground = p.base03;
          other_write.foreground = p.base08;
          other_execute.foreground = p.base0B;
          special_user_file.foreground = p.base0E;
          special_other.foreground = p.base0E;
          attribute.foreground = p.base04;
        };
        size = {
          major.foreground = p.base04;
          minor.foreground = p.base0C;
          number_byte.foreground = p.base05;
          number_kilo.foreground = p.base05;
          number_mega.foreground = p.base0A;
          number_giga.foreground = p.base09;
          number_huge.foreground = p.base08;
          unit_byte.foreground = p.base03;
          unit_kilo.foreground = p.base03;
          unit_mega.foreground = p.base0A;
          unit_giga.foreground = p.base09;
          unit_huge.foreground = p.base08;
        };
        users = {
          user_you.foreground = p.base0D;
          user_root.foreground = p.base08;
          user_other.foreground = p.base04;
          group_yours.foreground = p.base0D;
          group_other.foreground = p.base03;
          group_root.foreground = p.base08;
        };
        links = {
          normal.foreground = p.base0C;
          multi_link_file.foreground = p.base0E;
        };
        git = {
          new.foreground = p.base0B;
          modified.foreground = p.base0A;
          deleted.foreground = p.base08;
          renamed.foreground = p.base0C;
          typechange.foreground = p.base0E;
          ignored.foreground = p.base03;
          conflicted.foreground = p.base08;
        };
        git_repo = {
          branch_main.foreground = p.base0B;
          branch_other.foreground = p.base0D;
          git_clean.foreground = p.base0B;
          git_dirty.foreground = p.base0A;
        };
        security_context = {
          colon.foreground = p.base03;
          user.foreground = p.base05;
          role.foreground = p.base0E;
          typ.foreground = p.base0D;
          range.foreground = p.base0C;
        };
        file_type = {
          image.foreground = p.base0E;
          video.foreground = p.base0E;
          music.foreground = p.base0C;
          lossless.foreground = p.base0C;
          crypto.foreground = p.base0A;
          document.foreground = p.base05;
          compressed.foreground = p.base09;
          temp.foreground = p.base03;
          compiled.foreground = p.base04;
          build.foreground = p.base0A;
          source.foreground = p.base0D;
        };
        punctuation.foreground = p.base03;
        date.foreground = p.base04;
        inode.foreground = p.base03;
        blocks.foreground = p.base03;
        header.foreground = p.base04;
        octal.foreground = p.base09;
        flags.foreground = p.base0C;
        symlink_path.foreground = p.base0C;
        control_char.foreground = p.base08;
        broken_symlink.foreground = p.base08;
        broken_path_overlay.foreground = p.base08;
      };
    };

    sessionVariables = {
      RIPGREP_CONFIG_PATH = "/etc/xdg/ripgrep/config";
      BAT_CONFIG_PATH = "/etc/xdg/bat/config";
      EZA_CONFIG_DIR = "/etc/xdg/eza";
      FZF_DEFAULT_COMMAND = "fd --type f --strip-cwd-prefix --hidden --follow --exclude .git";
      FZF_CTRL_T_COMMAND = "fd --type f --strip-cwd-prefix --hidden --follow --exclude .git";
      FZF_ALT_C_COMMAND = "fd --type d --strip-cwd-prefix --hidden --follow --exclude .git";
      FZF_DEFAULT_OPTS = "--height=40% --layout=reverse --border=rounded";
    };
  };
}
