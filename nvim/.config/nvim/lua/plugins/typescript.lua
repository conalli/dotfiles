-- Resolve on each launch, not when DAP first loads. Stop at the repository boundary.
local function typescript_runtime()
  local dir = vim.fn.expand("%:p:h")
  while dir do
    for _, name in ipairs({ "tsx", "ts-node" }) do
      local path = vim.fs.joinpath(dir, "node_modules/.bin", name)
      if vim.fn.executable(path) == 1 then
        return path
      end
    end
    if vim.uv.fs_stat(vim.fs.joinpath(dir, ".git")) then
      break
    end
    local parent = vim.fs.dirname(dir)
    dir = parent ~= dir and parent or nil
  end
  if vim.bo.filetype == "typescriptreact" then
    vim.notify("TSX requires a project runtime or a project launch configuration", vim.log.levels.WARN)
    return require("dap").ABORT
  end
  return "node"
end

return {
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      local dap = require("dap")
      for _, ft in ipairs({ "typescript", "typescriptreact" }) do
        for _, cfg in ipairs(dap.configurations[ft] or {}) do
          if cfg.type == "pwa-node" and cfg.name == "Launch file" then
            cfg.runtimeExecutable = typescript_runtime
          elseif cfg.type == "pwa-node" and cfg.name == "Attach" then
            cfg.runtimeExecutable = nil
          end
        end
      end
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Prefer a compatible workspace compiler, then mise's tsc on PATH.
        tsc = { mason = false },
        astro = {
          -- Astro needs the JS SDK bundled by Mason, not the native TS 7 compiler.
          before_init = function(_, config)
            local sdk = LazyVim.get_pkg_path("astro-language-server", "node_modules/typescript/lib")
            config.init_options.typescript.tsdk = sdk
            config.init_options.typescript.serverPath = sdk .. "/tsserverlibrary.js"
          end,
        },
      },
    },
  },
}
