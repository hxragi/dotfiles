local capabilities = require("blink.cmp").get_lsp_capabilities({
  textDocument = {
    foldingRange = {
      dynamicRegistration = false,
      lineFoldingOnly = true,
    },
  },
})

vim.lsp.config("*", {
  capabilities = capabilities,
})

local group = vim.api.nvim_create_augroup("native-lsp", { clear = true })
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end

    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    map("n", "gd", function()
      Snacks.picker.lsp_definitions()
    end, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gr", function()
      Snacks.picker.lsp_references()
    end, "References")
    map("n", "gi", function()
      Snacks.picker.lsp_implementations()
    end, "Implementations")
    map("n", "gt", function()
      Snacks.picker.lsp_type_definitions()
    end, "Type definition")
    map("n", "K", vim.lsp.buf.hover, "Hover")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
    map({ "n", "x" }, "<leader>cf", function()
      require("conform").format({ async = true, lsp_format = "fallback" })
    end, "Format buffer")
    map("n", "<leader>cd", function()
      Snacks.picker.diagnostics_buffer()
    end, "Buffer diagnostics")
    map("n", "<leader>cs", function()
      Snacks.picker.lsp_symbols()
    end, "Document symbols")
  end,
})

vim.lsp.enable({
  "rust_analyzer",
  "ty",
  "ruff",
  "nixd",
  "lua_ls",
  "jdtls",
})
