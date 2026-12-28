# Noctalia Wayland desktop shell (bar, launcher, notifications, OSD).
# Uses the stock NixOS module (programs.noctalia) + build-time TOML validation
# via `noctalia config validate` (zero extra flake inputs; matches Hjem-only strategy).
# Palette, fonts, opacity, and wallpaper are intentionally omitted here until
# the SSoT theme module (modules/theme/) is wired (no hardcoded hex/font duplicates).
{
  config,
  pkgs,
  noctaliaPlugins,
  ...
}:
let
  cfg = config.programs.noctalia;
  tomlFormat = pkgs.formats.toml { };

  rawConfig = tomlFormat.generate "noctalia-config.toml" {
    # Minimal baseline config; theme palette/fonts belong in modules/theme/.
    wallpaper.default.path = "${config.theme.wallpaper}";
    # Stylix owns static GTK theming; disable Noctalia GTK/template mutation hooks.
    theme = {
      sync_color_scheme = false;
      templates = {
        enable_builtin_templates = false;
        enable_community_templates = false;
      };
    };
    plugins = {
      source = [
        {
          name = "official";
          kind = "path";
          location = "${noctaliaPlugins}";
          enabled = true;
        }
      ];
    };
  };

  validatedConfig =
    pkgs.runCommand "noctalia-config-validated.toml"
      {
        nativeBuildInputs = [ cfg.package ];
      }
      ''
        noctalia config validate ${rawConfig}
        cp ${rawConfig} "$out"
      '';
in
{
  imports = [ ../../theme/wallpaper.nix ];

  programs.noctalia = {
    enable = true;
    systemd = {
      enable = true;
      target = "graphical-session.target";
    };
    # Already explicitly managed by nixosModules.{networking,power}.
    recommendedServices.enable = false;
  };

  # Declarative, build-time validated config.
  environment.etc."noctalia/config.toml".source = validatedConfig;
}
