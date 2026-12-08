{
  flake.modules.homeManager.wayland-tools = { pkgs, ... }: {
    home.packages = [
      pkgs.wl-clipboard-rs
      pkgs.xwayland-satellite
    ];
  };
}
