# Neovim setup ported from the old dotfiles repo and managed with Nixvim.
{ pkgs, ... }:
let
  cord-server-fixed = pkgs.vimPlugins.cord-nvim.cord-server.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/main.rs --replace-fail '#![deny(warnings)]' ""
    '';
  });
  cord-nvim-fixed = pkgs.vimPlugins.cord-nvim.overrideAttrs (_: {
    postPatch = ''
      substituteInPlace lua/cord/server/fs/init.lua \
        --replace-fail \
          "or M.get_data_path()" \
          "or '${cord-server-fixed}'"
    '';
  });
in
{
  programs.nixvim = {
    enable = true;
    nixpkgs.useGlobalPackages = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    luaLoader.enable = true;

    globals = {
      mapleader = " ";
      maplocalleader = "\\";
      loaded_node_provider = 0;
      loaded_perl_provider = 0;
      loaded_python3_provider = 0;
      loaded_ruby_provider = 0;
    };

    opts = {
      # UI
      number = true;
      relativenumber = true;
      signcolumn = "yes";
      cursorline = true;
      laststatus = 3;
      cmdheight = 0;
      scrolloff = 8;
      termguicolors = true;
      winborder = "rounded";
      smoothscroll = true;
      guicursor = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20";
      fillchars = "eob: ";

      # Indentation
      tabstop = 2;
      shiftwidth = 2;
      expandtab = true;
      smartindent = true;

      # Search & splits
      ignorecase = true;
      smartcase = true;
      hlsearch = true;
      incsearch = true;
      splitright = true;
      splitbelow = true;

      # System & files
      clipboard = "unnamedplus";
      mouse = "";
      undofile = true;
      backup = false;
      swapfile = false;
      writebackup = false;
      updatetime = 200;
      timeoutlen = 400;
    };

    clipboard.providers.wl-copy.enable = true;

    extraPackages = with pkgs; [
      ripgrep
      fd
      wl-clipboard
      # LSP / formatters
      nixd
      nixfmt
      lua-language-server
      stylua
      ruff
      ty
      rust-analyzer
      rustfmt
      jdt-language-server
      shfmt
      yamlfmt
      taplo
    ];

    extraPlugins = with pkgs.vimPlugins; [
      vague-nvim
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
      lackluster-nvim
      snacks-nvim
      oil-nvim
      gitsigns-nvim
      mini-nvim
      cord-nvim-fixed
      blink-cmp
      conform-nvim
      (nvim-treesitter.withPlugins (parsers: [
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
      nvim-lspconfig
    ];

    extraConfigLua = ''
      vim.o.background = "dark"
      vim.cmd.colorscheme("vague")

      -- LSP logging & native ui2
      vim.lsp.log.set_level("warn")
      local ok_ui2, ui2 = pcall(require, "vim._core.ui2")
      if ok_ui2 then
        ui2.enable({ msg = { targets = "msg" } })
      end
    '';

    # Plugin/LSP configs ported from wrappers/neovim/config
    extraFiles = {
      "plugin/01-diagnostics.lua".source = ./plugin/01-diagnostics.lua;
      "plugin/02-keymaps.lua".source = ./plugin/02-keymaps.lua;
      "plugin/10-mini-icons.lua".source = ./plugin/10-mini-icons.lua;
      "plugin/20-snacks.lua".source = ./plugin/20-snacks.lua;
      "plugin/21-oil.lua".source = ./plugin/21-oil.lua;
      "plugin/22-gitsigns.lua".source = ./plugin/22-gitsigns.lua;
      "plugin/23-mini-statusline.lua".source = ./plugin/23-mini-statusline.lua;
      "plugin/24-cord.lua".source = ./plugin/24-cord.lua;
      "plugin/30-treesitter.lua".source = ./plugin/30-treesitter.lua;
      "plugin/31-blink-cmp.lua".source = ./plugin/31-blink-cmp.lua;
      "plugin/32-conform.lua".source = ./plugin/32-conform.lua;
      "plugin/33-mini-pairs.lua".source = ./plugin/33-mini-pairs.lua;
      "plugin/34-mini-surround.lua".source = ./plugin/34-mini-surround.lua;
      "plugin/40-lsp.lua".source = ./plugin/40-lsp.lua;

      "lsp/nixd.lua".source = ./lsp/nixd.lua;
      "lsp/lua_ls.lua".source = ./lsp/lua_ls.lua;
      "lsp/ruff.lua".source = ./lsp/ruff.lua;
      "lsp/ty.lua".source = ./lsp/ty.lua;
      "lsp/rust_analyzer.lua".source = ./lsp/rust_analyzer.lua;
      "lsp/jdtls.lua".source = ./lsp/jdtls.lua;
    };
  };
}
