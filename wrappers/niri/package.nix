{
  pkgs,
  wrapperModules,
}:
wrapperModules.niri.wrap {
  inherit pkgs;
  imports = [ ./default.nix ];
}
