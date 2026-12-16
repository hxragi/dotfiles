{ inputs, ... }: {
  flake-file.inputs.nix-wrapper-modules = {
    url = "github:nix-community/nix-wrapper-modules";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem = { pkgs, ... }: {
    packages.neovim = inputs.nix-wrapper-modules.wrappers.neovim.wrap [
      { inherit pkgs; }
      (
        {
          lib,
          pkgs,
          wlib,
          ...
        }:
        {
          imports = [ wlib.wrapperModules.neovim ];

          config = {
            settings = {
              config_directory = ./_neovim/config;
              aliases = [
                "vi"
                "vim"
                "vimdiff"
              ];
            };

            specs.general = [
              pkgs.vimPlugins.oxocarbon-nvim
              pkgs.vimPlugins.direnv-nvim
              pkgs.vimPlugins.nvim-autopairs
              pkgs.vimPlugins.blink-cmp
              pkgs.vimPlugins.cord-nvim
              pkgs.vimPlugins.nvim-lspconfig
              pkgs.vimPlugins.mini-statusline
              pkgs.vimPlugins.fidget-nvim
              pkgs.vimPlugins.mini-tabline
              pkgs.vimPlugins.fzf-lua
              pkgs.vimPlugins.nvim-tree-lua
              pkgs.vimPlugins.nvim-web-devicons
              pkgs.vimPlugins.conform-nvim
              (pkgs.vimPlugins.nvim-treesitter.withPlugins (parsers: [
                parsers.bash
                parsers.go
                parsers.gomod
                parsers.gosum
                parsers.gotmpl
                parsers.gowork
                parsers.java
                parsers.lua
                parsers.markdown
                parsers.markdown_inline
                parsers.nix
                parsers.python
                parsers.rust
                parsers.solidity
                parsers.toml
                parsers.vim
                parsers.vimdoc
                parsers.yaml
              ]))
            ];

            suffixVar = [
              {
                name = "NEOVIM_EXTRA_PACKAGES";
                data = [
                  "PATH"
                  ":"
                  (lib.makeBinPath [
                    pkgs.fzf
                    pkgs.wl-clipboard
                  ])
                ];
              }
            ];
          };
        }
      )
    ];
  };

  flake.modules.homeManager.neovim = { pkgs, ... }: {
    home = {
      packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.neovim ];

      sessionVariables.EDITOR = "nvim";
    };
  };
}
