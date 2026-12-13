#!/bin/sh
# Check by default. Only --install may install missing extensions.
set -eu
cd "$(dirname "$0")"
mode=${1:---check}
case "$mode" in --check|--install) ;; *) printf 'Usage: %s [--check|--install]\n' "$0" >&2; exit 2;; esac
[ "$#" -le 1 ] || exit 2
export LC_ALL=C
if ! awk 'NF != 1 || $0 !~ /^[a-z0-9_-]+\.[a-z0-9_-]+$/ || seen[$0]++ {exit 1} END {if (!NR) exit 1}' extensions.txt; then
  printf 'Invalid, duplicate or empty extension manifest.\n' >&2; exit 2
fi
code_bin=${CODE_BIN:-code}
list() {
  if [ -n "${VSCODE_EXTENSIONS_DIR:-}" ]; then set -- --extensions-dir "$VSCODE_EXTENSIONS_DIR" "$@"; fi
  if [ -n "${VSCODE_USER_DATA_DIR:-}" ]; then set -- --user-data-dir "$VSCODE_USER_DATA_DIR" "$@"; fi
  "$code_bin" "$@"
}
missing() {
  installed=$(list --list-extensions) || return 2
  printf '%s\n' "$installed" | awk 'NR==FNR {have[tolower($0)]=1;next} !($0 in have)' - extensions.txt
}
needed=$(missing) || exit 2
if [ -n "$needed" ] && [ "$mode" = --install ]; then
  while IFS= read -r id; do
    list --install-extension "$id" </dev/null
  done <<EOF
$needed
EOF
  needed=$(missing) || exit 2
fi
if [ -n "$needed" ]; then printf 'Missing extensions:\n%s\n' "$needed" >&2; exit 1; fi
printf 'All %s requested VS Code extensions present.\n' "$(awk 'END{print NR}' extensions.txt)"
