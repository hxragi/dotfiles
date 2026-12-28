# Single Source of Truth (SSoT) theme tokens.
# Exact values from ARCHITECTURE.md Sections 1.3 and 2.1-2.4.
{
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkOption types;

  colorType = types.strMatching "^#[0-9A-Fa-f]{6}$";
  mkColor =
    default: description:
    mkOption {
      type = colorType;
      inherit default description;
    };
in
{
  imports = [ ./wallpaper.nix ];

  options.theme = {
    scheme = mkOption {
      type = types.str;
      default = "nocturne-dark";
      description = "Name of the Base16 color scheme.";
    };

    polarity = mkOption {
      type = types.enum [
        "dark"
        "light"
      ];
      default = "dark";
      description = "Theme polarity.";
    };

    palette = {
      base00 = mkColor "#14161B" "Primary background.";
      base01 = mkColor "#1C1F27" "Raised background / status bar.";
      base02 = mkColor "#2A2F3A" "Selection / surface highlight.";
      base03 = mkColor "#5F6778" "Comments / muted / disabled.";
      base04 = mkColor "#A6ADBA" "Secondary foreground.";
      base05 = mkColor "#D7DCE5" "Default foreground (primary text).";
      base06 = mkColor "#E7EAF0" "Bright foreground.";
      base07 = mkColor "#F6F7FA" "Highest contrast foreground.";
      base08 = mkColor "#E67E80" "Red / errors / destructive.";
      base09 = mkColor "#E39A6A" "Orange / warnings / constants.";
      base0A = mkColor "#D9BF77" "Yellow / notices / classes.";
      base0B = mkColor "#A7C080" "Green / success / strings.";
      base0C = mkColor "#83C092" "Cyan / info / support.";
      base0D = mkColor "#7FBBB3" "Blue / primary accent / functions / links.";
      base0E = mkColor "#D699B6" "Magenta / keywords / special.";
      base0F = mkColor "#C48B76" "Brown / deprecated / muted accent.";
    };

    fonts = {
      sans = {
        name = mkOption {
          type = types.str;
          default = "Atkinson Hyperlegible";
          description = "Primary UI sans-serif font family.";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.atkinson-hyperlegible;
          description = "Package providing the UI sans-serif font.";
        };
        size = mkOption {
          type = types.ints.positive;
          default = 11;
          description = "UI sans-serif font size in pt.";
        };
      };

      mono = {
        name = mkOption {
          type = types.str;
          default = "CommitMono";
          description = "Primary monospace font family.";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.commit-mono;
          description = "Package providing the primary monospace font.";
        };
        size = mkOption {
          type = types.ints.positive;
          default = 11;
          description = "Monospace font size in pt.";
        };
      };

      monoAlt = {
        name = mkOption {
          type = types.str;
          default = "Paper Mono";
          description = "Alternative/fallback monospace font family.";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.paper-mono;
          description = "Package providing the alternative monospace font.";
        };
      };

      serif = {
        name = mkOption {
          type = types.str;
          default = "IBM Plex Serif";
          description = "Serif font family.";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.ibm-plex;
          description = "Package providing the serif font.";
        };
        size = mkOption {
          type = types.ints.positive;
          default = 12;
          description = "Serif font size in pt.";
        };
      };

      emoji = {
        name = mkOption {
          type = types.str;
          default = "Noto Color Emoji";
          description = "Emoji font family.";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.noto-fonts-color-emoji;
          description = "Package providing the emoji font.";
        };
      };

      terminalSize = mkOption {
        type = types.ints.positive;
        default = 11;
        description = "Terminal font size in pt.";
      };

      editorSize = mkOption {
        type = types.ints.positive;
        default = 11;
        description = "Editor font size in pt.";
      };
    };

    cursor = {
      name = mkOption {
        type = types.str;
        default = "Bibata-Modern-Ice";
        description = "Cursor theme name.";
      };
      package = mkOption {
        type = types.package;
        default = pkgs.bibata-cursors;
        description = "Package providing the cursor theme.";
      };
      size = mkOption {
        type = types.ints.positive;
        default = 24;
        description = "Logical cursor size in px.";
      };
    };

    icons = {
      name = mkOption {
        type = types.str;
        default = "Papirus-Dark";
        description = "Primary icon theme name.";
      };
      lightName = mkOption {
        type = types.str;
        default = "Papirus";
        description = "Light polarity fallback icon theme name.";
      };
      package = mkOption {
        type = types.package;
        default = pkgs.papirus-icon-theme;
        description = "Package providing the icon theme.";
      };
    };

    opacity = {
      terminal = mkOption {
        type = types.float;
        default = 0.97;
        description = "Terminal background opacity.";
      };
      popups = mkOption {
        type = types.float;
        default = 0.95;
        description = "Popup / notification / OSD background opacity.";
      };
      desktop = mkOption {
        type = types.float;
        default = 1.0;
        description = "Desktop surface opacity.";
      };
    };

    radius = {
      default = mkOption {
        type = types.ints.unsigned;
        default = 10;
        description = "Default corner radius in px.";
      };
      small = mkOption {
        type = types.ints.unsigned;
        default = 6;
        description = "Small corner radius in px (buttons/inputs).";
      };
    };

    border = {
      width = mkOption {
        type = types.ints.unsigned;
        default = 2;
        description = "Window border width in px.";
      };
    };

    gaps = {
      inner = mkOption {
        type = types.ints.unsigned;
        default = 4;
        description = "Compositor inner gap in px.";
      };
      outer = mkOption {
        type = types.ints.unsigned;
        default = 8;
        description = "Compositor outer gap in px.";
      };
    };

    padding = mkOption {
      type = types.ints.unsigned;
      default = 8;
      description = "Standard UI padding in px.";
    };
  };
}
