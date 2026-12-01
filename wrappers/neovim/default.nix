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
      config_directory = ./config;
      aliases = [
        "vi"
        "vim"
        "vimdiff"
      ];
    };

    specs.general = [
      pkgs.vimPlugins.catppuccin-nvim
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
      pkgs.vimPlugins.conform-nvim
      pkgs.vimPlugins.neorg
      pkgs.vimPlugins.img-clip-nvim
      (pkgs.vimPlugins.nvim-treesitter.withPlugins (parsers: [
        parsers.bash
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
            pkgs.lua-language-server
            pkgs.yaml-language-server
            pkgs.nixd
            pkgs.fzf
            pkgs.shfmt
            pkgs.stylua
            pkgs.nixfmt
            pkgs.yamlfmt
            pkgs.taplo
            pkgs.wl-clipboard
          ])
        ];
      }
    ];
  };
}
