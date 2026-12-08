{
  programs.prismnix.instances."Setsuna".file = {
    "config/visual-ratio/config.toml" = {
      copy = true;
      text = ''
        # Don't change this! Version used to track needed updates.
        version = 0
        enable = true
        aspectRatio = 1.5
        ratioStep = 0.5
      '';
    };
  };
}
