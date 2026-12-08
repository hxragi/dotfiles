{ inputs, ... }: {
  flake-file.inputs.serein.url = "github:ViceVerse-cz/Serein";

  flake.modules.homeManager.serein = { config, pkgs, ... }: let
    c = config.lib.stylix.colors.withHashtag;
    themeId = "catppuccin-mocha";

    package = {
      manifest = {
        api_version = 1;
        id = themeId;
        name = "Catppuccin Mocha";
        version = "1.0.0";
        author = "Stylix";
        license = "MIT";
        source = "";
        kind = "theme";
      };
      theme.dark.colors = {
        base = c.base00;
        sidebar = c.base00;
        chat = c.base00;
        raised = c.base01;
        hover = c.base01;
        selected = c.base02;
        border = c.base02;
        text_strong = c.base05;
        text = c.base05;
        muted = c.base04;
        link = c.base0D;
        accent = c.base07;
        accent_text = c.base00;
        positive = c.base0B;
        warning = c.base0A;
        danger = c.base08;
        mention_bg = c.base01;
        mention_text = c.base07;
      };
    };

    packageJson = builtins.toJSON package;
    stored = {
      local_theme = true;
      inherit package;
      grants = [ ];
      reviewed = false;
      sha256 = builtins.hashString "sha256" packageJson;
      download_bytes = builtins.stringLength packageJson;
    };
  in {
    home.packages = [ inputs.serein.packages.${pkgs.stdenv.hostPlatform.system}.serein ];

    xdg.dataFile = {
      "serein-development/extensions/themes/${themeId}/package.json".text = builtins.toJSON stored;
      "serein-development/extensions/themes/active.json".text = themeId;
    };
  };
}
