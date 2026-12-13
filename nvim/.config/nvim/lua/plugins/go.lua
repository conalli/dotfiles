-- Use the Go tools on PATH rather than installing a second set in Mason.
local external = {
  gopls = true,
  ["golangci-lint"] = true,
  delve = true,
  goimports = true,
  gofumpt = true,
  gomodifytags = true,
  impl = true,
}

return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(name)
        return not external[name]
      end, opts.ensure_installed or {})
    end,
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      -- Fall back to gopls, which the Go extra configures with gofumpt.
      opts.formatters_by_ft.go = nil
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { gopls = { mason = false } } },
    init = function()
      -- Run before normal formatting, respecting LazyVim's autoformat toggle.
      LazyVim.format.register({
        name = "Go imports",
        priority = 200,
        primary = false,
        sources = function(buf)
          if vim.bo[buf].filetype == "go" and #vim.lsp.get_clients({ bufnr = buf, name = "gopls" }) > 0 then
            return { "gopls" }
          end
          return {}
        end,
        format = function(buf)
          local client = vim.lsp.get_clients({ bufnr = buf, name = "gopls" })[1]
          if not client then
            return
          end
          local pos = { line = 0, character = 0 }
          local result, err = client:request_sync("textDocument/codeAction", {
            textDocument = vim.lsp.util.make_text_document_params(buf),
            range = { start = pos, ["end"] = pos },
            context = { only = { "source.organizeImports" }, diagnostics = {} },
          }, 3000, buf)
          if not result or result.err then
            vim.notify(err or (result and result.err.message) or "gopls timed out", vim.log.levels.WARN)
            return
          end
          for _, action in ipairs(result.result or {}) do
            if action.edit then
              vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
            end
          end
        end,
      })
    end,
  },
}
