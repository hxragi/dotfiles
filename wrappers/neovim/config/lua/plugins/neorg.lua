local ok, neorg = pcall(require, "neorg")
if not ok then
  return
end

local notes_dir = vim.fn.expand("~/documents/notes")
if vim.fn.isdirectory(notes_dir) == 0 then
  vim.fn.mkdir(notes_dir, "p")
end

neorg.setup({
  load = {
    ["core.defaults"] = {},
    ["core.concealer"] = {
      config = {
        icon_preset = "diamond",
      },
    },
    ["core.dirman"] = {
      config = {
        workspaces = {
          notes = notes_dir,
        },
        default_workspace = "notes",
      },
    },
    ["core.journal"] = {
      config = {
        workspace = "notes",
        strategy = "nested",
      },
    },
    ["core.summary"] = {},
    ["core.export"] = {},
    ["core.export.markdown"] = {
      config = {
        extensions = "all",
      },
    },
  },
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "norg",
  callback = function()
    vim.opt_local.conceallevel = 2
    vim.opt_local.concealcursor = "nc"
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.foldlevel = 99
  end,
})

vim.keymap.set("n", "<leader>ni", "<cmd>Neorg index<CR>", { desc = "Neorg: Open index" })
vim.keymap.set("n", "<leader>nr", "<cmd>Neorg return<CR>", { desc = "Neorg: Return" })
vim.keymap.set("n", "<leader>nj", "<cmd>Neorg journal today<CR>", { desc = "Neorg: Journal today" })
vim.keymap.set(
  "n",
  "<leader>ny",
  "<cmd>Neorg journal yesterday<CR>",
  { desc = "Neorg: Journal yesterday" }
)
vim.keymap.set(
  "n",
  "<leader>nt",
  "<cmd>Neorg journal tomorrow<CR>",
  { desc = "Neorg: Journal tomorrow" }
)
vim.keymap.set("n", "<leader>no", "<cmd>Neorg toc<CR>", { desc = "Neorg: Table of contents" })
vim.keymap.set("n", "<leader>nn", "<Plug>(neorg.dirman.new-note)", { desc = "Neorg: New note" })

vim.keymap.set("n", "<leader>nf", function()
  require("fzf-lua").files({ cwd = notes_dir })
end, { desc = "Neorg: Find notes" })

vim.keymap.set("n", "<leader>ng", function()
  require("fzf-lua").grep_project({ cwd = notes_dir })
end, { desc = "Neorg: Search notes" })
