{ pkgs, ... }:
{
  environment.systemPackages = builtins.attrValues {
    inherit (pkgs)
      wl-clipboard-rs
      xwayland-satellite
      ;
  };
}
