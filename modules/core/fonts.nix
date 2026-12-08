{
  flake.modules.nixos.fonts = { pkgs, ... }: {
    fonts.packages = [
      pkgs.noto-fonts
      pkgs.noto-fonts-color-emoji
      pkgs.jetbrains-mono
      pkgs.nerd-fonts.jetbrains-mono
    ];
  };
}
