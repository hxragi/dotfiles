{ pkgs, ... }:
let
  tomlFormat = pkgs.formats.toml { };
in
{
  environment.systemPackages = [ pkgs.herdr ];

  environment.etc."xdg/herdr/config.toml".source = tomlFormat.generate "herdr-config.toml" {
    update = {
      version_check = false;
      manifest_check = false;
    };
  };
}
