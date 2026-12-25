require("nvim-treesitter").setup()

local group = vim.api.nvim_create_augroup("native-treesitter", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev)
    pcall(vim.treesitter.start, ev.buf)
  end,
})
