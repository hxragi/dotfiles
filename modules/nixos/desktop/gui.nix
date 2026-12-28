# Essential GUI applications (Helium is configured in desktop/helium.nix).
{ pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.luciole
    pkgs.sioyek
    pkgs.qview
    pkgs.mpv
  ];
}
