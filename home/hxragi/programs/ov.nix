{ pkgs, ... }:
{
  home.packages = [
    pkgs.ov
  ];

  home.sessionVariables = {
    PAGER = "ov";
  };
}
