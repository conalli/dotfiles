-- One canonical absolute project root per line. Never inherit trust from a parent.
local function trusted(root)
  local path = vim.fn.stdpath("data") .. "/trusted-oxc-roots"
  local stat = vim.uv.fs_lstat(path)
  if not stat or stat.type ~= "file" or stat.nlink ~= 1 then
    return false
  end
  local ok, roots = pcall(vim.fn.readfile, path)
  return ok and vim.list_contains(roots, root)
end

-- A dependency or a Vite config alone does not opt a project into Oxc.
local function tool(file, name)
  local markers = { "." .. name .. "rc.json", "." .. name .. "rc.jsonc", name .. ".config.ts", name .. ".config.mts" }
  local dir = vim.fs.root(file, markers)
  local root = dir and vim.uv.fs_realpath(dir)
  if root and trusted(root) then
    local bin = root .. "/node_modules/.bin/" .. name
    if vim.fn.executable(bin) == 1 then
      return root, bin
    end
  end
end

return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(name)
        return name ~= "oxfmt" and name ~= "oxlint"
      end, opts.ensure_installed or {})
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        oxlint = {
          mason = false,
          root_dir = function(buf, on_dir)
            local root = tool(buf, "oxlint")
            if root then
              on_dir(root)
            end
          end,
          cmd = function(dispatchers, config)
            if not config.root_dir then
              return
            end
            local root, bin = tool(config.root_dir, "oxlint")
            if root == config.root_dir then
              return vim.lsp.rpc.start({ bin, "--lsp" }, dispatchers, { cwd = root })
            end
          end,
          -- Let the project's options.typeAware decide, not a search for the word "typescript".
          before_init = function(params, config)
            params.initializationOptions = { settings = config.settings }
          end,
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters = {
        oxfmt = {
          require_cwd = true,
          cwd = function(_, ctx)
            return (tool(ctx.filename, "oxfmt"))
          end,
          command = function(_, ctx)
            local _, bin = tool(ctx.filename, "oxfmt")
            return bin or ""
          end,
        },
      },
    },
  },
}
