{ inputs, ... }:
{
  flake.modules.homeManager.degenview =
    { pkgs, ... }:
    {
      home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.degenview ];
    };
}
