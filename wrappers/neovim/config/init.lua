require("options")
require("keymaps")
require("plugins")
require("lsp")

require("catppuccin").setup({
  flavour = "mocha",
  transparent_background = true,
  float = {
    transparent = true,
  },
})

vim.cmd.colorscheme("catppuccin-mocha")
