return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = { yaml = { "actionlint" } },
      linters = {
        actionlint = {
          condition = function(ctx)
            return ctx.filename:match("/%.github/workflows/[^/]+%.ya?ml$") ~= nil
          end,
        },
      },
    },
  },
}
