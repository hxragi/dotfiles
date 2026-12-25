{
  customPackages,
  pkgs,
  ...
}:
{
  environment.systemPackages = [
    customPackages.battlenet
    pkgs.umu-launcher
    pkgs.winetricks
  ];
}
