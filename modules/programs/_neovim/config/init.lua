require("options")
require("keymaps")
require("plugins")
require("lsp")

vim.opt.background = "dark"
vim.cmd.colorscheme("oxocarbon")

vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
