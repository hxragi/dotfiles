# Declarative VCS toolchain: git, delta, difftastic, jujutsu (jj).
# Delta styling is derived strictly from the SSoT `config.theme.palette`.
{
  config,
  pkgs,
  ...
}:
let
  p = config.theme.palette;
  isDark = config.theme.polarity == "dark";
  tomlFormat = pkgs.formats.toml { };
in
{
  environment.systemPackages = with pkgs; [
    delta
    difftastic
    jujutsu
  ];

  programs.git = {
    enable = true;
    package = pkgs.git;
    config = {
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      rebase.autoStash = true;
      merge.conflictstyle = "zdiff3";
      core.pager = "delta";
      interactive.diffFilter = "delta --color-only";
      diff = {
        colorMoved = "default";
        algorithm = "histogram";
      };
      alias = {
        difft = "-c diff.external=difft diff";
      };
      delta = {
        navigate = true;
        line-numbers = true;
        dark = isDark;
        light = !isDark;
        file-style = "${p.base0D} bold";
        file-decoration-style = "${p.base03} ul";
        hunk-header-style = "${p.base0E} syntax";
        hunk-header-decoration-style = "${p.base02} box";
        line-numbers-left-style = p.base03;
        line-numbers-right-style = p.base03;
        line-numbers-minus-style = p.base08;
        line-numbers-plus-style = p.base0B;
        line-numbers-zero-style = p.base03;
        minus-style = "syntax ${p.base01}";
        plus-style = "syntax ${p.base01}";
      };
    };
  };

  environment.etc."xdg/jj/config.toml".source = tomlFormat.generate "jj-config.toml" {
    ui = {
      default-command = "status";
      pager = "delta";
      diff-formatter = [
        "difft"
        "--color=always"
        "$left"
        "$right"
      ];
    };
  };
}
