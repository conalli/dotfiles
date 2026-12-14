# Maintain the dotfiles

[Package map](../README.md) · [Installation](installation.md)

## Before changing links

Start with `git -C "$HOME/dotfiles" status --short`. A commit alone does not protect untracked files, private settings or installed plugins. Keep a dated, access-restricted backup outside the checkout. Preserve symlinks as links and save their actual source files too. Keep private files out of shared archives. Record each link's literal target with `readlink` and verify backup contents before editing.

To restore, compare the saved version with current work, restore only the approved source files, then preview the affected package before relinking. Do not blindly copy a backup over the home directory.

## Work with Stow

Run from `~/dotfiles`. The repository's `.stowrc` targets `$HOME` and disables directory folding. Commands below use `starship` as an example.

| Task | Preview | Apply after review |
| --- | --- | --- |
| Link a package | `stow -nv starship` | `stow starship` |
| Reconcile added or renamed files | `stow -nRv starship` | `stow -R starship` |
| Unlink a package | `stow -nDv starship` | `stow -D starship` |

Editing an existing linked file requires no restow. Reload the relevant app. To add a package, mirror its home-relative path, e.g. `example/.config/example/config`, then preview `stow -nv example`. Keep generated files out of the package. Stow and Git use different ignore rules: `.gitignore` does not prevent deployment.

If Stow reports a conflict, inspect the exact destination and its parents with `ls -ld` and `readlink`. Compare a real file with the source locally. Back up and reconcile it before moving it aside. Never use blanket adoption or broad unlink operations. Avoid stowing the repository root, `brew/` or `docs/`.

Check links without following whole directory trees:

```sh
cd "$HOME/dotfiles"
stow -nv aerospace bat ghostty git mise nvim starship tmux uv vscode zsh
for p in "$HOME/.zshrc" "$HOME/.zprofile" "$HOME/.zshenv" "$HOME/.gitconfig" "$HOME/.config/"*; do
  if [ -L "$p" ] && [ ! -e "$p" ]; then printf 'Unresolved: %s\n' "$p"; fi
done
```

The loop only checks the listed paths and immediate non-hidden entries. For a nested file, compare its actual destination directly, for example:

```sh
test "$HOME/.config/tmux/tmux.conf" -ef "$HOME/dotfiles/tmux/.config/tmux/tmux.conf" && printf 'tmux link resolves correctly\n'
```

An empty Stow preview does not rule out cycles elsewhere.

## Homebrew and runtime checks

Edit `brew/Brewfile` by hand when adding an intentional dependency. Keep optional formulae commented until needed. Review `brew leaves` for candidates rather than overwriting the curated file. Check without requesting upgrades:

```sh
brew bundle check --file="$HOME/dotfiles/brew/Brewfile" --no-upgrade
```

Use `brew bundle --file="$HOME/dotfiles/brew/Brewfile" --no-upgrade` only when ready to install missing dependencies. It is not a dry run. Update formulae deliberately and verify the affected application afterwards.

### GUI applications

Compare registered casks with the [GUI manifest](../brew/Brewfile.apps). The bundle check tests for missing dependencies, not newer releases. The last command also lists potential updates for self-updating apps and casks without a pinned version.

```sh
brew list --cask --versions
brew bundle check --file="$HOME/dotfiles/brew/Brewfile.apps" --no-upgrade
brew outdated --cask --greedy
```

Check the app’s own version against `brew info --cask <name>` before upgrading. For a planned update, back up local data, quit the app and run `brew upgrade --cask <name>` for that cask only. Verify the version and settings after launch. Keep vendor and App Store updates separate.

Do not run `brew bundle cleanup` against either manifest in isolation: the other file’s entries may be treated as unlisted. Avoid `--zap` when preserving user data or Stow links.

### Runtime selections

Check global selections from `$HOME`, then repeat inside the project to identify overrides. Compare the first executable in `type -a` with the paths mise selects:

```sh
cd "$HOME"
uname -m
brew --prefix
type -a git mise go node pnpm python python3 uv rustc cargo starship
mise ls --current
for tool in go node pnpm python uv; do mise which "$tool"; done
```

When those paths resolve, inspect them without launching the runtimes:

```sh
file -L "$(command -v mise)"
for tool in go node pnpm python uv; do file -L "$(mise which "$tool")"; done
file -L "$(rustup which rustc)" "$(rustup which cargo)"
```

Look for `arm64` or a universal binary containing it. A script or shim is not proof of the runtime's architecture. Rebuild native dependencies from project manifests rather than copying virtual environments. Only after native runtimes are installed and checked, use `mise reshim --force` if mise-owned shims still point to a missing installation. Recheck resolution afterwards.

### Common toolchain issues

- **Python:** `only-system` excludes interpreters installed by uv but does not guarantee mise wins. Homebrew may supply Python for AWS CLI. Compare `uv python find --system` and `mise which python` outside a virtual environment. Install missing project versions with mise before recreating an environment.
- **pnpm:** `PNPM_HOME` is retained for data. Do not prepend a standalone pnpm installation ahead of mise. Prefer project dependencies and `pnpm exec` for local tools.
- **Go:** `gopls` handles editor formatting and import organisation. golangci-lint v2 includes Staticcheck by default; enable `goimports` under `formatters.enable` in the project's v2 config to use it with `golangci-lint fmt`. Scripts that invoke `staticcheck` or `goimports` directly still need the standalone commands.
- **Rust:** check `rustup show` for the host and project override. Rebuild host utilities with native Cargo rather than copying `~/.cargo/bin` from another Mac.
- **Git LFS:** if checkout fails with a missing filter, check `git lfs version` and the Brewfile first. Keep personal Git settings outside the linked config.

## Shell and plugin troubleshooting

In a fresh Zsh login terminal, `print -l -- $path` shows precedence. Compare `type -a` in the terminal and editor, since an application can inject its own tools. Check `.zshenv` for Cargo, `.zprofile` for Homebrew, and `.zshrc` for interactive mise activation, Starship and PATH changes. Check compiler variables with `printenv CPATH LIBRARY_PATH SDKROOT` directly in the shell. Apple's `xcrun` and `/usr/bin/python3` can set these for child processes even when the shell has not exported them. Do not paste a full environment dump into an issue.

Check syntax with `/bin/zsh -fn "$HOME/.zshrc"`. Sourcing the file is not a syntax check: it can install plugins. For a reviewed Zinit plugin, use `zinit update owner/repo` with its actual identifier in an initialized shell. Starship is managed by Homebrew, not Zinit.

In tmux, **Ctrl-Space** then **Shift-I** installs plugins; **Ctrl-Space** then **Shift-U** opens the update menu. Check `tmux show-environment -g TMUX_PLUGIN_MANAGER_PATH` in a running server. Expect `~/.config/tmux/plugins/` expanded to an absolute path. Existing servers may retain earlier settings; test a new server before reloading a shared session.

## Neovim maintenance

See [LazyVim](lazyvim.md) for provider ownership, keybindings and diagnostics. Preview new links with `stow -nv nvim` before `stow nvim`. A new Lua file in the checkout is not active until linked. Check both `lazyvim.json` (extras) and `lazy-lock.json` (plugin revisions) after changes. Keep plugin checkouts, Mason installations and compiled parsers outside Git.

## VS Code maintenance

Run `./scripts/vscode/install.sh --check` from the checkout to list missing extensions. See [VS Code](vscode.md) for updates, profile-local state and Python discovery. Do not Stow `scripts/`.

## Before committing

```sh
cd "$HOME/dotfiles"
git status --short --untracked-files=all
git diff --check
git diff --cached --check
git diff --cached --stat
```

Review the actual changes privately, including untracked files before staging and the staged diff afterwards. A move may appear as a deletion and an untracked file until both paths are staged. Never stage an entire directory without reviewing its contents. Keep credentials, machine-specific Git identity, histories and generated dependencies out of the repository. Use `git config --file "$HOME/.gitconfig.local"` for private Git settings. Ignore rules do not protect files already tracked by Git.
