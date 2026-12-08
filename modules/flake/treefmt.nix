{ inputs, ... }: {
  imports = [ inputs.treefmt-nix.flakeModule ];

  flake-file.inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem = {
    treefmt = {
      projectRootFile = "flake.nix";

      settings.excludes = [
        "secrets/*"
        "modules/packages/_sources/*"
        "modules/hosts/_shinoa/facter.json"
      ];

      programs = {
        nixfmt = {
          enable = true;
          strict = true;
          width = 100;
          indent = 2;
        };

        deadnix.enable = true;
        statix.enable = true;

        stylua = {
          enable = true;
          settings = {
            indent_type = "Spaces";
            indent_width = 2;
            column_width = 100;
          };
        };

        shfmt = {
          enable = true;
          indent_size = 2;
          simplify = true;
        };
        shellcheck.enable = true;

        taplo.enable = true;

        yamlfmt = {
          enable = true;
          settings.formatter.retain_line_breaks_single = true;
        };

        actionlint.enable = true;
      };
    };
  };
}
