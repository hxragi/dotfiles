{ inputs, ... }:
{
  flake.modules.homeManager.quiet-md =
    { pkgs, ... }:
    {
      home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.quiet-md ];
    };
}
