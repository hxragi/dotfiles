{
  flake.modules.nixos.fonts = { pkgs, ... }: {
    fonts.packages = [
      pkgs.geist-font
      pkgs.nerd-fonts.iosevka-term
      pkgs.ibm-plex
      pkgs.noto-fonts-color-emoji
    ];
  };
}
