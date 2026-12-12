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

Install any desired GUI apps separately. The following dependencies are **not** in the Brewfile:

- **Zsh:** `.zshenv` sources `~/.cargo/env` unconditionally. Install [Rust via rustup](https://rustup.rs/) first or defer the `zsh` package. `.zshrc` also calls `docker completion zsh`; provide a compatible Docker CLI before enabling it.
- **Git:** the shared config defines required Git LFS filters. Install `git-lfs` before working with LFS repositories, or defer `git` until ready. The shared filters are already configured; avoid rewriting the shared config with local settings.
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
stow -nv aerospace bat ghostty git mise starship tmux wezterm zsh
```

Check every path. Resolve conflicts individually using the [maintenance guide](maintenance.md). Only after the preview is clean:

```sh
stow aerospace bat ghostty git mise starship tmux wezterm zsh
```

If using Bat's custom theme, run `bat cache --build` and check `bat --list-themes` after linking it.

## 5. Bootstrap runtimes and plugins

Review `mise/.config/mise/config.toml`. From `$HOME`, not a project with its own version overrides, install the configured Node LTS and Python 3.12 runtimes:

```sh
cd "$HOME"
mise install
mise ls
```

These are moving version selectors, not a lockfile. Do not copy compiled toolchains from another architecture. See [runtime checks](maintenance.md) if an old installation is already present.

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
stow -nv aerospace bat ghostty git mise starship tmux wezterm zsh
for f in .zshenv .zprofile .zshrc; do /bin/zsh -fn "$HOME/$f" || break; done
command -v brew git mise starship tmux
git config --global --includes --get user.name >/dev/null && printf 'Git name configured\n'
git config --global --includes --get user.email >/dev/null && printf 'Git email configured\n'
```

Expect no new Stow actions for the packages installed. Syntax checks do not run startup scripts. Confirm the prompt, runtime resolution and tmux key bindings in the applications themselves.
