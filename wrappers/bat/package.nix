{
  pkgs,
  wrapperModules,
}:
wrapperModules.bat.wrap [
  { inherit pkgs; }
  { settings.style = "plain"; }
]
