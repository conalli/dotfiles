return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Use Apple LLDB and the rustup-managed analyzer.
      opts.ensure_installed = vim.tbl_filter(function(name)
        return name ~= "codelldb" and name ~= "rust-analyzer"
      end, opts.ensure_installed or {})
    end,
  },
  {
    "mrcjkb/rustaceanvim",
    init = function()
      -- LazyVim otherwise selects CodeLLDB whenever Mason is present.
      if vim.fn.has("mac") == 1 then
        vim.g.rustaceanvim = vim.tbl_deep_extend("force", vim.g.rustaceanvim or {}, {
          dap = {
            adapter = function()
              local path = vim.fn.systemlist({ "xcrun", "--find", "lldb-dap" })[1]
              if vim.v.shell_error ~= 0 or not path or vim.fn.executable(path) ~= 1 then
                return false
              end
              return { type = "executable", command = path, name = "lldb" }
            end,
            -- Use LLDB's console; the terminal launcher can time out on macOS.
            -- Resolve the toolchain's printers before launch, even on a cached build.
            load_rust_types = false,
            configuration = function()
              local cfg = { name = "Rust", type = "lldb", request = "launch", console = "internalConsole" }
              local root = vim.fn.systemlist({ "rustc", "--print", "sysroot" })[1]
              if vim.v.shell_error == 0 and root then
                local script = vim.fs.joinpath(root, "lib/rustlib/etc/lldb_lookup.py")
                if vim.fn.filereadable(script) == 1 then
                  cfg.initCommands = { "command script import " .. vim.json.encode(script) }
                end
              end
              return cfg
            end,
          },
        })
      end
    end,
    opts = {
      server = {
        -- Let rustup select the project's toolchain, independent of Mason's PATH.
        cmd = { (vim.env.CARGO_HOME or vim.fn.expand("~/.cargo")) .. "/bin/rust-analyzer" },
        default_settings = {
          ["rust-analyzer"] = { check = { command = "clippy" } },
        },
      },
    },
  },
}
