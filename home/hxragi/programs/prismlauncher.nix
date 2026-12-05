{ pkgs, ... }:
{
  programs.prismlauncher = {
    enable = true;
    package = pkgs.prismlauncher.override {
      jdks = [
        pkgs.temurin-jre-bin-25
      ];
      additionalLibs = [
        pkgs.libxi
        pkgs.libxcursor
        pkgs.libxrandr
        pkgs.libxxf86vm
      ];
    };
  };
}
