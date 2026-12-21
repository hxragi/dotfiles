{
  flake.modules.homeManager.opencode = {
    programs.opencode = {
      enable = true;
      settings = {
        model = "opencode/deepseek-v4.1-flash-free";
      };
    };
  };
}
