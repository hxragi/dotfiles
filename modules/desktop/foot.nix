{ inputs, ... }: {
  flake.modules.homeManager.foot =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      c = config.lib.stylix.colors;
      font = config.stylix.fonts.monospace.name;
      fontSize = config.stylix.fonts.sizes.terminal;

      wrappedFoot = inputs.nix-wrapper-modules.wrappers.foot.wrap [
        { inherit pkgs; }
        {
          settings = {
            main = {
              font = "${font}:size=${toString fontSize}";
              term = "xterm-256color";
            };

            mouse.hide-when-typing = "yes";

            colors-dark = {
              alpha = 0.91;
              background = c.base00;
              foreground = c.base05;
              regular0 = c.base00;
              regular1 = c.base08;
              regular2 = c.base0B;
              regular3 = c.base0A;
              regular4 = c.base0D;
              regular5 = c.base0E;
              regular6 = c.base0C;
              regular7 = c.base05;
              bright0 = c.base03;
              bright1 = c.base08;
              bright2 = c.base0B;
              bright3 = c.base0A;
              bright4 = c.base0D;
              bright5 = c.base0E;
              bright6 = c.base0C;
              bright7 = c.base07;
            };
          };
        }
      ];
    in
    {
      stylix.targets.foot.enable = false;
      home.packages = [ wrappedFoot ];

      systemd.user.services.foot-server = {
        Unit = {
          Description = "Foot terminal server";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
          ConditionEnvironment = "WAYLAND_DISPLAY";
        };

        Service = {
          Type = "simple";
          ExecStart = "${lib.getExe wrappedFoot} --server";
          Restart = "on-failure";
          RestartSec = 1;
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
