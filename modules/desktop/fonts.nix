{ lib, pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = lib.mkForce false;
    packages = builtins.attrValues {
      inherit (pkgs)
        geist-font
        ibm-plex
        noto-fonts-color-emoji
        ;
      iosevka-term = pkgs.nerd-fonts.iosevka-term;
    };
  };
}
