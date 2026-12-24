#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/terminal-test.XXXXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
export HOME="$TEST_DIR/home"
export XDG_CONFIG_HOME="$TEST_DIR/custom config"
mkdir -p "$HOME" "$XDG_CONFIG_HOME/lazygit"
mkdir -p "$HOME/.vim"
printf 'existing Vim data\n' > "$HOME/.vim/keep.txt"
printf 'old Vim\n' > "$HOME/.vimrc"
printf 'old IdeaVim\n' > "$HOME/.ideavimrc"
printf 'old shared Vim\n' > "$HOME/.vim/shared.vim"
if [[ "$(uname -s)" == Darwin ]]; then
  iterm_profiles="$HOME/Library/Application Support/iTerm2/DynamicProfiles/janhaesen-servers.json"
  mkdir -p "$(dirname "$iterm_profiles")"
  printf 'old iTerm profiles\n' > "$iterm_profiles"
fi
printf 'old shell\n' > "$HOME/.zshrc"
printf 'old prompt\n' > "$XDG_CONFIG_HOME/starship.toml"
ln -s "$TEST_DIR/missing" "$HOME/.zprofile"
printf 'old lazygit\n' > "$XDG_CONFIG_HOME/lazygit/config.yml"
"$ROOT_DIR/install.sh" >/dev/null
backup=("$HOME"/.terminal-setup-backups/backup.*)
[[ ${#backup[@]} == 1 && -d "${backup[0]}" ]]
[[ "$(cat "${backup[0]}/zshrc")" == 'old shell' ]]
[[ "$(cat "${backup[0]}/starship.toml")" == 'old prompt' ]]
[[ "$(cat "${backup[0]}/lazygit.yml")" == 'old lazygit' ]]
[[ "$(cat "${backup[0]}/vimrc")" == 'old Vim' ]]
[[ "$(cat "${backup[0]}/ideavimrc")" == 'old IdeaVim' ]]
[[ "$(cat "${backup[0]}/vim-shared.vim")" == 'old shared Vim' ]]
[[ "$(cat "$HOME/.vim/keep.txt")" == 'existing Vim data' ]]
[[ -L "${backup[0]}/zprofile" && "$(readlink "${backup[0]}/zprofile")" == "$TEST_DIR/missing" ]]
[[ "$(readlink "$HOME/.zshrc")" == "$ROOT_DIR/zshrc" ]]
[[ "$(readlink "$XDG_CONFIG_HOME/starship.toml")" == "$ROOT_DIR/config/starship.toml" ]]
[[ "$(readlink "$HOME/.vimrc")" == "$ROOT_DIR/vim/vimrc" ]]
[[ "$(readlink "$HOME/.ideavimrc")" == "$ROOT_DIR/vim/ideavimrc" ]]
[[ "$(readlink "$HOME/.vim/shared.vim")" == "$ROOT_DIR/vim/shared.vim" ]]
if [[ "$(uname -s)" == Darwin ]]; then
  [[ "$(readlink "$iterm_profiles")" == "$ROOT_DIR/config/iterm2/server-profiles.json" ]]
  [[ "$(cat "${backup[0]}/iterm2-servers.json")" == 'old iTerm profiles' ]]
fi
"$ROOT_DIR/install.sh" >/dev/null
backups_after=("$HOME"/.terminal-setup-backups/backup.*)
[[ ${#backups_after[@]} == 1 ]]
"$ROOT_DIR/doctor.sh" >/dev/null
if command -v vim >/dev/null 2>&1; then
  if ! vim -N -i NONE -n -es -V1"$TEST_DIR/vim.log" -u "$HOME/.vimrc" \
    -S "$ROOT_DIR/tests/vim.vim" >"$TEST_DIR/vim-output.log" 2>&1; then
    cat "$TEST_DIR/vim.log" >&2
    exit 1
  fi
  # Undo must survive closing Vim and reopening the file in another process.
  vim -N -i NONE -n -es -u "$HOME/.vimrc" "$HOME/undo-check.txt" \
    -c 'normal! u' \
    -c "call assert_equal('before', getline(1))" \
    -c 'if !empty(v:errors) | cquit | endif' -c 'qa!'
fi
# Follow the documented manual restore procedure.
rm "$HOME/.zshrc"
mv "${backup[0]}/zshrc" "$HOME/.zshrc"
[[ "$(cat "$HOME/.zshrc")" == 'old shell' ]]
if "$ROOT_DIR/doctor.sh" >/dev/null; then
  echo 'doctor must reject a missing managed link' >&2
  exit 1
fi
printf 'Terminal installation tests passed.\n'
