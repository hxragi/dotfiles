{ customPackages, ... }:
{
  programs.steam = {
    enable = true;
    extraCompatPackages = [ customPackages.proton-cachyos ];
  };
}
