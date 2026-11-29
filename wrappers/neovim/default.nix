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

    specs.general = with pkgs.vimPlugins; [
      catppuccin-nvim
      direnv-nvim
      nvim-autopairs
      blink-cmp
      cord-nvim
      nvim-lspconfig
      mini-statusline
      fidget-nvim
      mini-tabline
      fzf-lua
      nvim-tree-lua
      conform-nvim
      neorg
      img-clip-nvim
      (nvim-treesitter.withPlugins (
        parsers: with parsers; [
          bash
          java
          lua
          markdown
          markdown_inline
          nix
          python
          rust
          solidity
          toml
          vim
          vimdoc
          yaml
        ]
      ))
    ];

    suffixVar = [
      {
        name = "NEOVIM_EXTRA_PACKAGES";
        data = [
          "PATH"
          ":"
          (lib.makeBinPath (
            with pkgs;
            [
              lua-language-server
              yaml-language-server
              nixd
              fzf
              shfmt
              selene
              stylua
              nixfmt
              yamlfmt
              taplo
              wl-clipboard
            ]
          ))
        ];
      }
    ];
  };
}
