local map = vim.keymap.set

map({ "n", "v", "i" }, "<F1>", "<Nop>", { desc = "Disable accidental help" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Oil file explorer
map("n", "-", "<cmd>Oil --float<CR>", { desc = "Open Oil file explorer" })
map("n", "<leader>e", "<cmd>Oil --float<CR>", { desc = "Open Oil file explorer" })

-- Snacks picker
map("n", "<leader>ff", function()
  Snacks.picker.files()
end, { desc = "Find files" })
map("n", "<leader>fg", function()
  Snacks.picker.grep()
end, { desc = "Grep project" })
map("n", "<leader>fb", function()
  Snacks.picker.buffers()
end, { desc = "Buffers" })
map("n", "<leader>fr", function()
  Snacks.picker.recent()
end, { desc = "Recent files" })
map("n", "<leader>fh", function()
  Snacks.picker.help()
end, { desc = "Help tags" })
map("n", "<leader>fc", function()
  Snacks.picker.colorschemes()
end, { desc = "Colorschemes" })

-- Buffers
map("n", "<leader>bd", function()
  Snacks.bufdelete()
end, { desc = "Delete buffer" })
map("n", "<leader>bo", function()
  Snacks.bufdelete.other()
end, { desc = "Delete other buffers" })
map("n", "<leader><Left>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader><Right>", "<cmd>bnext<CR>", { desc = "Next buffer" })

-- Git
map("n", "<leader>gg", function()
  Snacks.lazygit()
end, { desc = "Lazygit" })
map("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<CR>", { desc = "Preview hunk" })
map("n", "<leader>gr", "<cmd>Gitsigns reset_hunk<CR>", { desc = "Reset hunk" })
map("n", "<leader>gb", "<cmd>Gitsigns blame_line<CR>", { desc = "Blame line" })
