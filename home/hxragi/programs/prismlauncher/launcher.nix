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

    settings = {
      JavaPath = "${pkgs.temurin-jre-bin-25}/bin/java";
      MaxMemAlloc = 8064;
      JvmArgs = "-XX:+UseZGC -XX:SoftMaxHeapSize=5G -XX:+DisableExplicitGC -XX:+AlwaysPreTouch";
      AutomaticJavaDownload = false;
      AutomaticJavaSwitch = false;
      IgnoreJavaCompatibility = true;
      IgnoreJavaWizard = true;
      UseDiscreteGpu = true;
      UseNativeGLFW = true;
      FallbackMRBlockedMods = 2;
      ApplicationTheme = "system";
      IconTheme = "pe_colored";
      Language = "en_US";
    };
  };

  programs.prismnix = {
    enable = true;
    package = null;
  };
}
