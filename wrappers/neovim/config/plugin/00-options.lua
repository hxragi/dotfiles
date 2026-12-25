-- UI
vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.laststatus = 3
vim.o.cmdheight = 0
vim.o.scrolloff = 8
vim.o.termguicolors = true
vim.o.winborder = "rounded"
vim.o.smoothscroll = true
vim.o.guicursor = "n-v-c-sm:block,i-ci-ve:ver25,r-cr-o:hor20"
vim.o.fillchars = "eob: "

-- Indentation (default)
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.expandtab = true
vim.o.smartindent = true

-- Search & splits
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = true
vim.o.incsearch = true
vim.o.splitright = true
vim.o.splitbelow = true

-- System & files
vim.o.clipboard = "unnamedplus"
vim.o.mouse = ""
vim.o.undofile = true
vim.o.backup = false
vim.o.swapfile = false
vim.o.writebackup = false
vim.o.updatetime = 200
vim.o.timeoutlen = 400

-- Disable unused providers
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- LSP logging & native ui2
vim.lsp.log.set_level("warn")
require("vim._core.ui2").enable({ msg = { targets = "msg" } })
