{ inputs, ... }: {
  imports = [
    inputs.prismnix.homeModules.prismnix
    ./launcher.nix
    ./setsuna
  ];
}
