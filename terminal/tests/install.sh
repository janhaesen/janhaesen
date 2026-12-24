#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/terminal-test.XXXXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
export HOME="$TEST_DIR/home"
export PATH="$ROOT_DIR/tests/bin:$PATH"
[[ "$(command -v defaults)" == "$ROOT_DIR/tests/bin/defaults" ]]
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
[[ -f "$HOME/.ideavimrc.local" && ! -s "$HOME/.ideavimrc.local" ]]
printf 'sethandler <C-E> a:ide\n' > "$HOME/.ideavimrc.local"
if [[ "$(uname -s)" == Darwin ]]; then
  [[ "$(readlink "$iterm_profiles")" == "$ROOT_DIR/config/iterm2/server-profiles.json" ]]
  [[ "$(cat "${backup[0]}/iterm2-servers.json")" == 'old iTerm profiles' ]]
else
  [[ ! -e "$HOME/defaults.log" ]]
fi
"$ROOT_DIR/install.sh" >/dev/null
[[ "$(cat "$HOME/.ideavimrc.local")" == 'sethandler <C-E> a:ide' ]]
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

# Exercise the macOS branch on Linux CI too, using a fresh preferences store.
if [[ "$(uname -s)" != Darwin ]]; then
  mkdir "$TEST_DIR/bin"
  printf '#!/bin/sh\necho Darwin\n' > "$TEST_DIR/bin/uname"
  printf '#!/bin/sh\nexit 0\n' > "$TEST_DIR/bin/plutil"
  chmod +x "$TEST_DIR/bin/uname" "$TEST_DIR/bin/plutil"
  export PATH="$TEST_DIR/bin:$PATH"
fi
export HOME="$TEST_DIR/mac"
export XDG_CONFIG_HOME="$HOME/.config"
mkdir "$HOME"
echo 1 > "$HOME/defaults.-g.ApplePressAndHoldEnabled"
echo 1 > "$HOME/defaults.com.jetbrains.intellij.ApplePressAndHoldEnabled"
echo 0 > "$HOME/defaults.com.example.editor.ApplePressAndHoldEnabled"
echo 5 > "$HOME/defaults.-g.KeyRepeat"
echo 15 > "$HOME/defaults.-g.InitialKeyRepeat"
"$ROOT_DIR/install.sh" >/dev/null
[[ ! -e "$HOME/defaults.-g.ApplePressAndHoldEnabled" ]]
[[ "$(defaults read com.googlecode.iterm2 ApplePressAndHoldEnabled)" == 0 ]]
[[ "$(defaults read com.jetbrains.intellij ApplePressAndHoldEnabled)" == 0 ]]
[[ "$(defaults read com.example.editor ApplePressAndHoldEnabled)" == 0 ]]
[[ "$(defaults read -g KeyRepeat)" == 2 ]]
[[ "$(defaults read -g InitialKeyRepeat)" == 15 ]]
backup=("$HOME"/.terminal-setup-backups/backup.*/macos-key-repeat.txt)
grep -Fxq -- '-g ApplePressAndHoldEnabled 1' "${backup[0]}"
grep -Fxq 'com.googlecode.iterm2 ApplePressAndHoldEnabled unset' "${backup[0]}"
grep -Fxq 'com.jetbrains.intellij ApplePressAndHoldEnabled 1' "${backup[0]}"
grep -Fxq -- '-g KeyRepeat 5' "${backup[0]}"
cp "$HOME/defaults.log" "$TEST_DIR/expected-defaults.log"
"$ROOT_DIR/install.sh" >/dev/null
"$ROOT_DIR/doctor.sh" >/dev/null
cmp "$HOME/defaults.log" "$TEST_DIR/expected-defaults.log"

# Both old installers wrote a global override. Neither should survive a reinstall.
echo 1 > "$HOME/defaults.-g.ApplePressAndHoldEnabled"
if "$ROOT_DIR/doctor.sh" > "$TEST_DIR/doctor.log"; then
  echo 'doctor must detect an explicit global true even with correct app overrides' >&2
  exit 1
fi
grep -Fq -- '-g ApplePressAndHoldEnabled is 1 (expected unset)' "$TEST_DIR/doctor.log"
cmp "$HOME/defaults.log" "$TEST_DIR/expected-defaults.log"
"$ROOT_DIR/install.sh" >/dev/null
printf 'delete -g ApplePressAndHoldEnabled\n' >> "$TEST_DIR/expected-defaults.log"
cmp "$HOME/defaults.log" "$TEST_DIR/expected-defaults.log"
"$ROOT_DIR/doctor.sh" >/dev/null

# Detect a global false and conflicting iTerm override without writing.
echo 0 > "$HOME/defaults.-g.ApplePressAndHoldEnabled"
echo 1 > "$HOME/defaults.com.googlecode.iterm2.ApplePressAndHoldEnabled"
echo 120 > "$HOME/defaults.-g.InitialKeyRepeat"
if "$ROOT_DIR/doctor.sh" > "$TEST_DIR/doctor.log"; then
  echo 'doctor must detect incorrect macOS key repeat settings' >&2
  exit 1
fi
grep -Fq -- '-g ApplePressAndHoldEnabled is 0 (expected unset)' "$TEST_DIR/doctor.log"
grep -Fq 'com.googlecode.iterm2 ApplePressAndHoldEnabled is 1 (expected false)' "$TEST_DIR/doctor.log"
grep -q 'InitialKeyRepeat' "$TEST_DIR/doctor.log"
cmp "$HOME/defaults.log" "$TEST_DIR/expected-defaults.log"
"$ROOT_DIR/install.sh" >/dev/null
[[ ! -e "$HOME/defaults.-g.ApplePressAndHoldEnabled" ]]
[[ "$(defaults read com.googlecode.iterm2 ApplePressAndHoldEnabled)" == 0 ]]
[[ "$(defaults read com.jetbrains.intellij ApplePressAndHoldEnabled)" == 0 ]]
[[ "$(defaults read -g InitialKeyRepeat)" == 20 ]]
"$ROOT_DIR/doctor.sh" >/dev/null
printf 'Terminal installation tests passed.\n'
