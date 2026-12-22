require("conform").setup({
  format_after_save = {
    lsp_format = "fallback",
  },
  formatters_by_ft = {
    rust = { "rustfmt" },
    python = { "ruff_format", "ruff_organize_imports" },
    nix = { "nixfmt" },
    lua = { "stylua" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    yaml = { "yamlfmt" },
    toml = { "taplo" },
  },
})
