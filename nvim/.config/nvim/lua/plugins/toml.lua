-- Keep this separate from nvim-lspconfig's Go import hook: lazy.nvim replaces duplicate init handlers.
-- Tombi can reorder schema-defined keys. Keep formatting manual by default.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("toml_manual_format", { clear = true }),
  pattern = "toml",
  callback = function(event)
    vim.b[event.buf].autoformat = false
  end,
})

return {
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { tombi = { mason = false } } },
  },
}
