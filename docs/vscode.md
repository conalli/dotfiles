# Visual Studio Code on Apple Silicon

[Homebrew Cask](../brew/Brewfile.apps) installs the app and `code` launcher. GNU Stow links only `settings.json` and `keybindings.json` into `~/Library/Application Support/Code/User/`. Both files use JSON with comments. Profiles, extension binaries, login state, sync data, history, snippets and project settings stay outside the repository.

## Set up or check a Mac

Follow [installation](installation.md) first. Quit VS Code before replacing existing configuration. Check for conflicts and back up local files before moving them aside. Never use `--adopt` to resolve a conflict automatically.

```sh
cd "$HOME/dotfiles"
code --version
stow -nv vscode
```

Expect `arm64` and only the two intended links (or no changes). After review, run `stow vscode`. Verify the files and check the [extension manifest](../scripts/vscode/extensions.txt):

```sh
cd "$HOME/dotfiles"
for name in settings.json keybindings.json; do
  file="Library/Application Support/Code/User/$name"
  test -L "$HOME/$file" && test "$HOME/$file" -ef "$PWD/vscode/$file" || printf 'Check link: %s\n' "$file"
done
./scripts/vscode/install.sh --check
```

The [installer](../scripts/vscode/install.sh) checks by default. After reviewing the list, use `./scripts/vscode/install.sh --install` to install missing IDs. It does not pin versions, update existing extensions deliberately or prune extras. Packs may add dependencies. Compare `code --list-extensions --show-versions` with the intended baseline after installation. Avoid running extension provisioning in a remote terminal. Never replace `HOME` when testing the macOS GUI: it can hide the login keychain.

## Editor and tools

- Catppuccin Mocha, relative line numbers and VSCodeVim with Space as leader. `Ctrl+Shift+N` creates a terminal in terminal focus, a folder in Explorer, or a window elsewhere.
- Install the [Go tools](installation.md), including `golangci-lint` v2 for linting on save. Verify `golangci-lint version` in the integrated terminal. The extension does not auto-update these tools. VS Code uses its extension's bundled Rust Analyzer; LazyVim uses rustup. Keep the Rust toolchain on PATH.
- Select the mise global Python via **Python: Select Interpreter** outside a project. Check `mise which python` from home. Prefer a project's own `.venv` in the project. Pylance uses strict checking and Ruff formats Python. If Python Environments reports missing Homebrew executables while mise is selected, check the actual interpreter and Pylance logs first. The discovery tool can misclassify mise shims. Do not create Homebrew aliases to silence these warnings.
- ShellCheck and Tombi use `/opt/homebrew/bin`. SQLite uses `/usr/bin/sqlite3`.
- `clang-format.executable` points to `/Library/Developer/CommandLineTools/usr/bin/clang-format`. If you switch to full Xcode, run `xcrun --find clang-format`. If the configured binary is missing or you want Xcode's version, use the returned executable path in a local profile or trusted workspace override rather than changing the Stow-linked settings for every Mac.
- GitLens automatic GitKraken MCP provisioning is off. GitLens may still download a native GitKraken CLI for other features. Copilot Chat enablement is profile-local, not reproduced by Stow; the tracked Copilot setting turns off automatic completions only. Do not copy profile databases or credentials into Git.

## Web projects

Prettier remains the default for configured JavaScript and TypeScript files. Oxc is off by default. For a trusted project with local Oxlint and Oxfmt binaries, lint configuration and Node available in the login shell, opt in via the project's `.vscode/settings.json`, for example:

```json
{
  "oxc.enable": true,
  "[typescript]": { "editor.defaultFormatter": "oxc.oxc-vscode" }
}
```

Check the Oxc output channels and format a disposable file. Select other languages explicitly if needed. Avoid duplicate ESLint and Oxlint rules or save actions. Do not enable project tooling in untrusted checkouts.
