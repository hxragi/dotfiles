local workspace_root = vim.fn.stdpath("cache") .. "/jdtls/workspace"

vim.api.nvim_create_user_command("JdtlsClean", function()
  vim.fn.delete(workspace_root, "rf")
  vim.notify("Cleared jdtls workspace cache: " .. workspace_root, vim.log.levels.INFO)
  vim.cmd("lsp restart jdtls")
end, { desc = "Clear jdtls workspace cache and restart jdtls" })

return {
  cmd = function(dispatchers, config)
    local project = vim.fn.fnamemodify(config.root_dir or vim.fn.getcwd(), ":p:h:t")
    local workspace_dir = workspace_root .. "/" .. project
    return vim.lsp.rpc.start({ "jdtls", "-data", workspace_dir }, dispatchers, {
      cwd = config.cmd_cwd,
      env = config.cmd_env,
      detached = config.detached,
    })
  end,
  filetypes = { "java" },
  root_markers = {
    { ".project", "src" },
    { "build.gradle", "build.gradle.kts", "pom.xml" },
    { "settings.gradle", "settings.gradle.kts", ".git" },
  },
}
