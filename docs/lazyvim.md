# LazyVim on macOS

[Install the toolchains first](installation.md). Neovim reads individual links under `~/.config/nvim` from the [nvim package](../nvim/.config/nvim/). Edit the source or the link. After adding files, preview `stow -nv nvim` from the repository root, then run `stow nvim` and restart. Never stow `docs` or `brew`.

## Working in the editor

Space is the leader. Press it and pause for which-key. In the table, a capital letter means Shift. Catppuccin Mocha is the default theme. Snacks includes hidden files in Files, Grep and Explorer, but still respects ignore rules. This avoids needing Option-H, reserved by AeroSpace.

| After Space | Action |
| --- | --- |
| `ff` / `fc` / `sg` | Find project files / live configuration / grep project |
| `cf` | Format the buffer or selection |
| `uf` / `uF` | Toggle automatic formatting globally / for this buffer |
| `um` | Toggle Markdown rendering in a Markdown buffer |
| `db` / `dc` / `dt` | Toggle breakpoint / start or continue / terminate |
| `di` / `dO` / `do` | Step into / over / out |
| `du` / `de` | Toggle debugging panels / evaluate expression |
| `tr` / `tt` / `tT` | Test nearest / file / working directory |
| `tl` / `td` | Repeat last test / debug nearest test |
| `ts` / `to` / `tO` | Toggle test summary / show output / toggle output panel |
| `tw` / `tS` | Toggle file watch / stop tests |

## Tool ownership

| Area | What runs and where it comes from |
| --- | --- |
| Editor | Homebrew Neovim, tree-sitter CLI, fd, ripgrep and LazyGit. lazy.nvim manages plugins. nvim-treesitter installs parsers. |
| Lua | Mason: Lua language server and StyLua. |
| Go | mise Go; `gopls` and Delve from `~/go/bin`. On save, gopls organises imports before formatting with gofumpt enabled. No standalone goimports required. |
| Rust | rustup supplies rust-analyzer, rust-src, rustfmt and Clippy. Rustaceanvim uses the rustup proxy, so install components for project-pinned toolchains too. |
| JavaScript and TypeScript | Compatible workspace `tsc` or mise TypeScript 7. Native TypeScript provides the language server; older builds can disagree with the editor. No global ts-node or tsx required. |
| Astro and Tailwind | Mason supplies both servers. Astro uses its own JavaScript TypeScript SDK, not the native compiler. Tailwind activation depends on project detection. |
| JSON and YAML | Mason JSON and YAML servers with SchemaStore. Schema downloads need network access. Hidden ancestor directories can prevent workflow or Compose schema matching. |
| TOML | Homebrew Tombi, with crates.nvim for Cargo. Formatting is manual by default because schema rules can reorder entries. Preview with `tombi format --diff path/to/file.toml`. |
| Markdown | Mason Markdown Oxide and render-markdown.nvim in normal mode. No mandatory Markdown formatter. |
| Shell and Git | Mason Bash Language Server and shfmt; Homebrew ShellCheck. Git config highlighting uses Tree-sitter. Zsh is not Bash: use `zsh -n` for syntax checks. No Fish setup. |
| Docker | Mason Dockerfile server and Microsoft Compose service; Homebrew Hadolint. Compose also uses YAML schema validation. The alternative Docker server is disabled; DCLint is not configured. |
| GitHub Actions | Homebrew actionlint via nvim-lint, scoped to `.github/workflows/*.yml` and `.yaml`. Reuses ShellCheck and existing YAML support. No separate GitHub language server or token. |

### Project-local Oxc

**Trust is required before either tool runs.** Review the project and its dependencies first. From the directory containing the Oxc config, use `pwd -P` to get its canonical path. Put that exact absolute path on its own line in `~/.local/share/nvim/trusted-oxc-roots` (or `:echo stdpath('data')` to locate the data directory). Create a regular, private file, not a link. No globs, `~` expansion or inherited trust. Restart Neovim after adding or removing a path. Trust applies to code at that path, including future changes. Never add an unreviewed checkout. This setting only gates Oxc, not other project tools.

Oxlint and Oxfmt are independent opt-ins. Each needs its own config and corresponding `node_modules/.bin` executable at that config's root. A Vite config alone is not enough. For a new pnpm project that wants both, run from its root:

```sh
pnpm add -D typescript oxlint oxlint-tsgolint oxfmt
pnpm exec oxlint --init
pnpm exec oxfmt --init
```

For type-aware linting set `options.typeAware` to `true` in the Oxlint configuration. Do not initialise over an existing project's choices. Oxc tools are not installed globally or via Mason.

## Debugging and tests

Use a trusted project; debugging and testing execute project code. Run from the package or workspace root. Check `:pwd` before running a whole directory. VS Code launch configurations may need translation; review them before use.

- **Go:** set a breakpoint and use `Space dc` for an application or `Space td` inside a test. Neotest uses neotest-golang and `go test`. Debug runs can be labelled skipped by the adapter; use `Space tr` for the normal result.
- **Rust:** use `:RustLsp debuggables` to select a Cargo target. Rustaceanvim supplies the Neotest adapter and uses `cargo test`. On macOS, `xcrun` resolves Apple's LLDB adapter. Its internal console avoids terminal-launch timeouts but is not an interactive stdin terminal. Rust's bundled LLDB formatters are loaded from the active toolchain. CodeLLDB and cargo-nextest are not required.
- **JavaScript and TypeScript:** Mason supplies Microsoft's JS debug adapter. Use Launch file or Attach. Standalone TS launch searches upward for project-local `tsx` or `ts-node`, then uses Node for erasable syntax. TSX needs a compatible runner or project launch configuration. For compiled code, enable source maps and match the project's output path; short-lived code can finish before a mapped breakpoint binds. Use the project's own test script, not a global runner.
- **Deferred:** Python editor, debugger and test tools; Jest and Vitest editor adapters; browser-specific launch profiles. Existing Python runtimes and virtual environments are independent of these choices.

## Checks and updates

1. Open a relevant file after restart. Use `:checkhealth`, `:checkhealth vim.lsp`, `:ConformInfo`, `:Mason` and `:Lazy`. For a missing executable, check `:echo exepath('gopls')` or substitute the expected command. Inspect attached clients with `:lua vim.print(vim.lsp.get_clients({bufnr = 0}))`.
2. Check the provider before installing anything. A missing project formatter outside an opted-in project is expected. Don't install every optional remote host, media converter or language runtime listed by health checks. For missing schema hints, check the filename, project path and network access before adding servers.
3. Review plugin changes with `:Lazy check`. Update deliberately, check the diff, and test before committing new pins. To restore, use a reviewed lockfile and `:Lazy restore`, then restart. Use `:TSUpdate` for parser updates. Mason's registry and packages are independent of the plugin lockfile; review `:Mason` separately.
4. Update external tools through their owner: Homebrew, mise, rustup or the [Go install commands](installation.md). Recheck PATH in a new terminal. See [maintenance](maintenance.md) for backups and link checks.
5. After editing plugin overrides, test a Go save with a missing import and a TOML save with intentional spacing. Multiple `init` functions for one lazy.nvim plugin can replace each other. Use disposable files and check the effective behaviour, not just Lua syntax.
