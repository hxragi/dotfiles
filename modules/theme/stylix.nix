{ inputs, ... }: {
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules = {
    nixos.stylix = { pkgs, ... }: {
      imports = [ inputs.stylix.nixosModules.stylix ];

      stylix = {
        enable = true;
        autoEnable = true;
        polarity = "dark";
        image = ./_assets/wallpaper.png;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

        cursor = {
          package = pkgs.catppuccin-cursors.mochaLavender;
          name = "catppuccin-mocha-lavender-cursors";
          size = 24;
        };

        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font Mono";
          };
          sansSerif = {
            package = pkgs.noto-fonts;
            name = "Noto Sans";
          };
          serif = {
            package = pkgs.noto-fonts;
            name = "Noto Serif";
          };
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
          sizes = {
            terminal = 16;
            applications = 12;
            desktop = 12;
            popups = 20;
          };
        };
      };
    };

    homeManager.stylix = {
      stylix.targets = {
        fnott.enable = false;
        hyprlock.enable = false;
        neovim.enable = false;
        gtk.colors.override.base0D = "b4befe";
      };
    };
  };
}
