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

Install any desired GUI apps separately. The following dependencies are **not** in the Brewfile:

- **Zsh:** `.zshenv` sources `~/.cargo/env` unconditionally. Install [Rust via rustup](https://rustup.rs/) first or defer the `zsh` package. `.zshrc` also calls `docker completion zsh`; provide a compatible Docker CLI before enabling it.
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
stow -nv aerospace bat ghostty git mise starship tmux uv wezterm zsh
```

Check every path. Resolve conflicts individually using the [maintenance guide](maintenance.md). Only after the preview is clean:

```sh
stow aerospace bat ghostty git mise starship tmux uv wezterm zsh
```

If using Bat's custom theme, run `bat cache --build` and check `bat --list-themes` after linking it.

## 5. Bootstrap runtimes and plugins

Review `mise/.config/mise/config.toml`. From `$HOME`, not a project with its own version overrides, install Node LTS and the latest Go, pnpm, Python and uv:

```sh
cd "$HOME"
mise install
mise ls --current
mise exec -- uv python find --system
```

These selectors move over time. For projects that need Python 3.12, run `mise install python@3.12` without changing the global default. If a project's `.python-version` pins a patch release, install that exact version instead. The `uv` package disables uv-managed Python; check that the interpreter above matches `mise which python`.

Rust uses rustup, not mise. With Cargo on PATH, check `rustup show active-toolchain` for `stable-aarch64-apple-darwin`. For the optional exercises CLI, run `cargo install --locked rustlings`.

To install the optional Go tools, run these commands from `$HOME`. The shell includes `~/go/bin`. Set `GOBIN` for each install so the tools stay there when mise upgrades Go, rather than inside a version-specific directory.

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

## 6. Verify

In the new terminal, with the relevant packages enabled:

```sh
cd "$HOME/dotfiles"
stow -nv aerospace bat ghostty git mise starship tmux uv wezterm zsh
for f in .zshenv .zprofile .zshrc; do /bin/zsh -fn "$HOME/$f" || break; done
command -v brew git mise starship tmux
git lfs version
aws --version
mise ls --current
git config --global --includes --get user.name >/dev/null && printf 'Git name configured\n'
git config --global --includes --get user.email >/dev/null && printf 'Git email configured\n'
```

Expect no new Stow actions for the packages installed. Syntax checks do not run startup scripts. Confirm the prompt, runtime resolution and tmux key bindings in the applications themselves.
