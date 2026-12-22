local icons_base = "https://raw.githubusercontent.com/hxragi/dotfiles/main/modules/programs/_neovim/cord-icons/"

require("cord").setup({
  editor = { tooltip = "Neovim" },
  idle = { enabled = false },
  display = {
    theme = "void",
    flavor = "dark",
  },
  assets = {
    rust = { icon = icons_base .. "rust.png" },
    python = { icon = icons_base .. "python.png" },
    nix = { icon = icons_base .. "nix.png" },
    lua = { icon = icons_base .. "lua.png" },
    java = { icon = icons_base .. "java.png" },
    sh = { icon = icons_base .. "bash.png" },
    markdown = { icon = icons_base .. "markdown.png" },
    toml = { icon = icons_base .. "toml.png" },
    vim = { icon = icons_base .. "vim.png" },
    yaml = { icon = icons_base .. "yaml.png" },
  },
})
