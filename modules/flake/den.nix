{ inputs, ... }: {
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.flake-parts.flakeModules.partitions
    inputs.den.flakeModule
  ];

  flake-file.inputs = {
    den.url = "github:vic/den";
  };
}
