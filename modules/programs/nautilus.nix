{
  flake.modules.nixos.nautilus = { pkgs, ... }: {
    environment.gnome.excludePackages = [ pkgs.nautilus ];
  };
}
