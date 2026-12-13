return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        markdown_oxide = {
          capabilities = { workspace = { didChangeWatchedFiles = { dynamicRegistration = true } } },
        },
      },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    opts = {
      render_modes = { "n" },
      code = { sign = false, width = "block", right_pad = 1 },
      heading = { sign = false, icons = {} },
      checkbox = { enabled = true },
    },
    config = function(_, opts)
      local render = require("render-markdown")
      render.setup(opts)
      Snacks.toggle({
        name = "Render Markdown",
        get = render.get,
        set = render.set,
      }):map("<leader>um")
    end,
  },
}
