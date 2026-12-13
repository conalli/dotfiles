local compose = "yaml.docker-compose"

vim.filetype.add({
  filename = {
    ["Dockerfile.py"] = "dockerfile",
    ["Dockerfile_app"] = "dockerfile",
  },
  pattern = {
    ["compose%.ya?ml"] = compose,
    ["compose%..+%.ya?ml"] = compose,
    ["docker%-compose%.ya?ml"] = compose,
    ["docker%-compose%..+%.ya?ml"] = compose,
  },
})
vim.treesitter.language.register("yaml", compose)

return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Hadolint is already supplied by Homebrew.
      opts.ensure_installed = vim.tbl_filter(function(name)
        return name ~= "hadolint"
      end, opts.ensure_installed or {})
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        docker_language_server = { enabled = false },
      },
    },
  },
}
