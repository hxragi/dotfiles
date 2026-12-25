{
  lib,
  pkgs,
  wrapperModules,
}:
wrapperModules.neovim.wrap [
  { inherit pkgs; }
  {
    settings = {
      config_directory = ./config;
      aliases = [
        "vi"
        "vim"
        "vimdiff"
      ];
    };

    specs.general = [
      pkgs.vimPlugins.vague-nvim
      (pkgs.vimUtils.buildVimPlugin {
        name = "vesper-nvim";
        src = pkgs.fetchFromGitHub {
          owner = "datsfilipe";
          repo = "vesper.nvim";
          rev = "1717b1ad657c94bec3fc2bdebb0c55452d9fe46d";
          hash = "sha256-Tx621yTfTu3dLctXKPaJy6rZn2YvWP8eFAJoVvEeR/c=";
        };
        nvimRequireCheck = "vesper";
      })
      pkgs.vimPlugins.lackluster-nvim
      pkgs.vimPlugins.snacks-nvim
      pkgs.vimPlugins.oil-nvim
      pkgs.vimPlugins.gitsigns-nvim
      pkgs.vimPlugins.mini-nvim
      pkgs.vimPlugins.cord-nvim
      pkgs.vimPlugins.blink-cmp
      pkgs.vimPlugins.conform-nvim
      (pkgs.vimPlugins.nvim-treesitter.withPlugins (parsers: [
        parsers.rust
        parsers.python
        parsers.nix
        parsers.lua
        parsers.java
        parsers.bash
        parsers.markdown
        parsers.markdown_inline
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
            pkgs.ripgrep
            pkgs.fd
            pkgs.wl-clipboard
          ])
        ];
      }
    ];
  }
]
