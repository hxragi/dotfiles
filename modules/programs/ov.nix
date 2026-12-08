{
  flake.modules.homeManager.ov = { pkgs, ... }: {
    home = {
      packages = [ pkgs.ov ];
      sessionVariables.PAGER = "ov";
    };
  };
}
