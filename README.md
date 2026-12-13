# dotfiles

Zsh and development tools for **Apple Silicon macOS**. GNU Stow links configuration files into `$HOME`. Homebrew installs tools, mise manages language versions, and plugin managers keep downloaded code outside this repository. The shell expects Homebrew at `/opt/homebrew`.

**New Mac?** Start with [Installation](docs/installation.md). The Brewfile alone does not provide every shell dependency. For updates, backups and troubleshooting, see [Maintenance](docs/maintenance.md).

## Quick start on a prepared Mac

From an existing checkout with GNU Stow installed, preview one package first:

```sh
cd "$HOME/dotfiles"
stow -nv starship
```

If the proposed links look right and there are no conflicts, run `stow starship`. For the full set, preview first:

```sh
stow -nv aerospace bat ghostty git mise nvim starship tmux uv vscode wezterm zsh
```

Use explicit package names. **Do not run `stow .` or `stow *`**: the repository also contains documentation and provisioning files. Run Stow from the repository root so it reads `.stowrc`.

## Package map

Each package mirrors a path under `$HOME`. For example, `ghostty/.config/ghostty/config` supplies `~/.config/ghostty/config`. With `--no-folding`, application directories stay real and Stow links individual files.

| Package | Live files |
| --- | --- |
| `aerospace` | `~/.config/aerospace/aerospace.toml` |
| `bat` | `~/.config/bat/config` and the Catppuccin Mocha theme under `~/.config/bat/themes/` |
| `ghostty` | `~/.config/ghostty/config` |
| `git` | `~/.gitconfig`, which includes the private `~/.gitconfig.local` |
| `mise` | `~/.config/mise/config.toml` |
| `nvim` | [LazyVim](docs/lazyvim.md) under `~/.config/nvim/`, including plugin pins |
| `starship` | `~/.config/starship/starship.toml` |
| `tmux` | `~/.config/tmux/tmux.conf` |
| `uv` | `~/.config/uv/uv.toml` |
| `vscode` | [VS Code](docs/vscode.md) settings and keybindings under `~/Library/Application Support/Code/User/` |
| `wezterm` | `~/.config/wezterm/wezterm.lua` |
| `zsh` | `~/.zshenv`, `~/.zprofile`, `~/.zshrc` |

[`brew/Brewfile`](brew/Brewfile) lists required formulae and commented optional tools. [`brew/Brewfile.apps`](brew/Brewfile.apps) is separate and lists only selected GUI casks. Docker Desktop and JetBrains Toolbox use vendor installers; App Store apps stay in the App Store. Homebrew provides Neovim; the `nvim` package configures it. Finish [runtime setup](docs/installation.md) before first launch.

## Toolchains

- Homebrew supplies the CLI tools, including Git LFS and AWS CLI.
- [mise](mise/.config/mise/config.toml) selects Node LTS, TypeScript 7 and the latest Go, pnpm, Python and uv. Projects can select a different Python with `.python-version`.
- [uv](uv/.config/uv/uv.toml) uses existing interpreters for environments and dependencies. Install Python versions with mise.
- rustup manages Rust independently. See [installation](docs/installation.md) for Rust, Go utilities and optional Python 3.12 support.

## What belongs here

Track reusable settings, not credentials, personal Git identity, histories, plugin checkouts, virtual environments or compiled runtimes. Editing a linked file changes the checkout. Review the diff before sharing it.
