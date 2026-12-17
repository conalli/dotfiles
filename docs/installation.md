# Install on a new Apple Silicon Mac

[Package map](../README.md) · [Maintenance](maintenance.md)

Work through these steps individually. Keep the original terminal open until a second login shell works. If a destination already exists, stop and compare it with the proposed source. Do not overwrite a working configuration.

## 1. Prepare a native terminal

```sh
uname -m
xcode-select -p
```

Expect `arm64` and a developer directory. If Command Line Tools are missing, run `xcode-select --install`, complete the installer, then check again. If the shell reports `x86_64`, switch to a native terminal first.

Install [Homebrew](https://brew.sh/) using its official instructions if absent. Initialize the current shell without adding a second startup block:

```sh
eval "$(/opt/homebrew/bin/brew shellenv zsh)"
brew --prefix
```

The prefix should be `/opt/homebrew`. The `zsh` package provides this initialization for future login shells.

## 2. Get the checkout and tools

If `~/dotfiles` already exists, inspect `git -C "$HOME/dotfiles" status --short` rather than cloning over it. For a new checkout, copy the repository's clone URL and substitute it for the placeholder:

```sh
git clone REPOSITORY_URL "$HOME/dotfiles"
cd "$HOME/dotfiles"
```

Review `brew/Brewfile`. Install missing formulae without requesting upgrades to already installed formulae, then verify:

```sh
brew bundle --file="$HOME/dotfiles/brew/Brewfile" --no-upgrade
brew bundle check --file="$HOME/dotfiles/brew/Brewfile" --no-upgrade
```

The Brewfile includes AWS CLI and Git LFS. The `git` package already defines the required LFS filters. Check `git lfs version` rather than rewriting the global Git config. Configure AWS credentials separately, outside this checkout.

The Brewfile also installs Tombi. Check `tombi --version` and launch Neovim with Homebrew on `PATH`. The `nvim` package uses Tombi directly for TOML; leave LazyVim's Taplo extra disabled. Formatting is manual by default because schemas can reorder entries. Use `tombi format --diff path/to/file.toml` to preview changes or `tombi lint path/to/file.toml` to validate a file.

### Optional GUI applications

The optional [GUI manifest](../brew/Brewfile.apps) installs AeroSpace, Blender, Ghostty, Raindrop.io, Spotify, Visual Studio Code and Zoom. It does not restore private profiles or logins. Zoom uses a system-wide installer and may request administrator authentication.

AeroSpace comes from the [developer’s tap](https://github.com/nikitabobko/homebrew-tap/blob/main/Casks/aerospace.rb). It is not Apple-notarized and the cask removes quarantine from the app and CLI. If you accept this, add the tap and trust only that cask on Homebrew versions requiring explicit trust:

```sh
brew tap nikitabobko/tap
brew trust --cask nikitabobko/tap/aerospace
```

On a new Mac, check the manifest first, then run the install command only if you want the listed apps:

```sh
brew bundle check --file="$HOME/dotfiles/brew/Brewfile.apps" --no-upgrade
```

```sh
brew bundle install --file="$HOME/dotfiles/brew/Brewfile.apps" --no-upgrade
```

On an existing Mac, check both `/Applications` and `~/Applications` before installing. If an app already exists outside Homebrew, back up the app and its data before changing how it is managed. Do not force an overwrite. Install Docker Desktop and drivers through their vendors and restore App Store apps through the App Store. Review music software, licences and plug-ins separately before opening older projects.

For VS Code, review [editor setup and extension provisioning](vscode.md). The cask installs the application, not the extensions. Do not Stow `scripts/`.

Ghostty and VS Code use **FiraCode Nerd Font Mono**. Neither Brewfile installs it. Check Font Book first. If the family is missing, run `brew install --cask font-fira-code-nerd-font`, then restart both apps.

### Other prerequisites

The following dependencies are **not** in the CLI Brewfile:

- **Rust before Zsh:** The managed `.zshenv` sources `~/.cargo/env` unconditionally. For a new [rustup](https://rustup.rs/) installation, pass `--no-modify-path` to `rustup-init` so it does not create a conflicting `~/.zshenv`. If using the official shell installer, append `-s -- --no-modify-path` to its `sh` command. Then run `. "$HOME/.cargo/env"` in the current shell. If `~/.zshenv` already exists as a regular file, compare it with `zsh/.zshenv` and preserve any custom settings before moving it aside. Stow will not replace it even if the contents match.
- **Docker before Zsh:** `.zshrc` calls `docker completion zsh`. Defer the `zsh` package until both Cargo and the Docker CLI are available.
- **tmux:** install TPM as described below before launching a configured server.

```sh
test -r "$HOME/.cargo/env" && printf 'Cargo environment present\n'
command -v docker
git lfs version
```

## 3. Prepare private Git settings

If `~/.gitconfig.local` already exists, preserve it and review it privately. Otherwise create it with `umask 077` in a subshell, then edit it locally:

```sh
(umask 077; set -C; : > "$HOME/.gitconfig.local")
```

Set `user.name` and `user.email` in that file. On macOS, the following selects the Keychain helper without saving credentials in Git:

```sh
git config --file "$HOME/.gitconfig.local" credential.helper osxkeychain
```

If `~/.gitconfig` exists, back it up and reconcile the settings before stowing `git`. Keep private values in the local include. Avoid `git config --global` for personal settings once the global file is linked into the repository.

## 4. Link selected packages

Run from `~/dotfiles`. Omit packages whose prerequisites are not ready from **both** commands. The first command is a simulation:

```sh
cd "$HOME/dotfiles"
stow -nv aerospace bat ghostty git mise nvim starship tmux uv vscode zsh
```

Check every path. Resolve conflicts individually using the [maintenance guide](maintenance.md). Only after the preview is clean:

```sh
stow aerospace bat ghostty git mise nvim starship tmux uv vscode zsh
```

If using Bat's custom theme, run `bat cache --build` and check `bat --list-themes` after linking it.

## 5. Bootstrap runtimes and plugins

Review `mise/.config/mise/config.toml`. From `$HOME`, not a project with its own version overrides, install Node LTS, TypeScript 7 and the latest Go, pnpm, Python and uv:

```sh
cd "$HOME"
mise install
mise ls --current
mise exec -- tsc --version
mise exec -- uv python find --system
```

If you linked `nvim`, finish the toolchain steps below before opening the editor. The TypeScript extra uses the native `tsc --lsp` server, not Mason. It prefers a compatible workspace compiler and falls back to mise's TypeScript 7. Older projects can still build with their pinned version, but editor diagnostics may differ.

These selectors move over time. For projects that need Python 3.12, run `mise install python@3.12` without changing the global default. If a project's `.python-version` pins a patch release, install that exact version instead. The `uv` package disables uv-managed Python; check that the interpreter above matches `mise which python`.

Rust uses rustup, not mise. From `$HOME`, with Cargo on PATH, install the editor components and check the active toolchain:

```sh
rustup show active-toolchain
rustup component add rust-analyzer rust-src rustfmt clippy
rustup which rust-analyzer
rust-analyzer --version
```

Expect `stable-aarch64-apple-darwin` on a new Apple Silicon setup. Rustaceanvim uses the rustup proxy in `${CARGO_HOME:-$HOME/.cargo}/bin`, not Mason. If a project pins another toolchain, check `rustup show active-toolchain` in that project and install the components for that toolchain too. For the optional exercises CLI, run `cargo install --locked rustlings`.

Install `gopls` for Go editing and `dlv` for debugging. The VS Code Go profile also requires `golangci-lint` v2 for linting on save. The last two tools, `govulncheck` and `bootdev`, are optional. Run the commands you need from `$HOME`. Setting `GOBIN` keeps the tools in `~/go/bin` on the shell's PATH across mise upgrades.

```sh
mise exec -- env GOBIN="$HOME/go/bin" go install golang.org/x/tools/gopls@latest
mise exec -- env GOBIN="$HOME/go/bin" go install github.com/go-delve/delve/cmd/dlv@latest
mise exec -- env GOBIN="$HOME/go/bin" go install github.com/golangci/golangci-lint/v2/cmd/golangci-lint@latest
mise exec -- env GOBIN="$HOME/go/bin" go install golang.org/x/vuln/cmd/govulncheck@latest
mise exec -- env GOBIN="$HOME/go/bin" go install github.com/bootdotdev/bootdev@latest
```

For tmux, first check whether `~/.config/tmux/plugins/tpm` exists. Only if absent, install the [TPM](https://github.com/tmux-plugins/tpm) checkout:

```sh
git clone https://github.com/tmux-plugins/tpm "$HOME/.config/tmux/plugins/tpm"
```

Start a new tmux server and press **Ctrl-Space**, then **Shift-I** to install the configured plugins. If macOS intercepts Ctrl-Space, check the input-source keyboard shortcut.

Open a new login terminal. The Zsh configuration clones Zinit if missing and loads the declared plugins and snippets. First startup requires network access and executes third-party code; review `zsh/.zshrc` beforehand. Do not clone plugins inside this repository.

### First Neovim launch

From a new terminal, run the checks below before opening a project. If you skipped `nvim`, first preview `stow -nv nvim` from `~/dotfiles`, then run `stow nvim` after resolving conflicts. Do not clone another starter over the Stow links.

```sh
cd "$HOME"
command -v nvim node npm tsc tree-sitter gopls dlv rust-analyzer
xcrun --find lldb-dap
nvim
```

The first launch downloads executable plugins. Let lazy.nvim finish, run `:Lazy restore` for the recorded plugin revisions, then restart. Open a representative source file and allow Mason and Tree-sitter to finish installing their tools. Run `:checkhealth` and follow the [LazyVim guide](lazyvim.md) to check individual providers. The lockfile covers plugins, not external runtimes, Mason packages or parsers.

## 6. Verify

In the new terminal, with the relevant packages enabled:

```sh
cd "$HOME/dotfiles"
stow -nv aerospace bat ghostty git mise nvim starship tmux uv vscode zsh
for f in .zshenv .zprofile .zshrc; do /bin/zsh -fn "$HOME/$f" || break; done
command -v brew git mise starship tmux
git lfs version
aws --version
mise ls --current
git config --global --includes --get user.name >/dev/null && printf 'Git name configured\n'
git config --global --includes --get user.email >/dev/null && printf 'Git email configured\n'
```

Expect no new Stow actions for the packages installed. Syntax checks do not run startup scripts. Confirm the prompt, runtime resolution and tmux key bindings in the applications themselves.
