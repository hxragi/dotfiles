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
      geist-mono = pkgs.nerd-fonts.geist-mono;
    };
    fontconfig = {
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel.rgba = "rgb";
    };
  };
}
