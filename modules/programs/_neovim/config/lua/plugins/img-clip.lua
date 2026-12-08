local ok, img_clip = pcall(require, "img-clip")
if not ok then
  return
end

img_clip.setup({
  default = {
    dir_path = "assets",
    file_name = "%Y-%m-%d-%H%M%S",
    prompt_for_file_name = false,
  },
  filetypes = {
    norg = {
      template = ".image $FILE_PATH",
    },
  },
})

vim.keymap.set("n", "<leader>np", "<cmd>PasteImage<CR>", { desc = "Paste image from clipboard" })
