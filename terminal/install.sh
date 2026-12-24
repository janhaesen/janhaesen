#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
INSTALL_PACKAGES=false
INSTALL_CODEX=false
for option in "$@"; do
  case "$option" in
    --with-brew) INSTALL_PACKAGES=true ;;
    --with-codex) INSTALL_CODEX=true ;;
    -h|--help) printf 'Usage: %s [--with-brew] [--with-codex]\n' "$0"; exit 0 ;;
    *) printf 'Unknown argument: %s\n' "$option" >&2; exit 2 ;;
  esac
done

# Resolve coaching conflicts before changing any terminal links.
if "$INSTALL_CODEX"; then
  "$ROOT_DIR/coaching/setup.sh" install
fi

if "$INSTALL_PACKAGES"; then
  if ! command -v brew >/dev/null 2>&1; then
    echo 'Homebrew is required for --with-brew; install it first and retry.' >&2
    exit 1
  fi
  brew bundle --file "$ROOT_DIR/Brewfile"
fi

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR=''
ensure_backup_dir() {
  if [[ -z "$BACKUP_DIR" ]]; then
    mkdir -p "$HOME/.terminal-setup-backups"
    BACKUP_DIR="$(mktemp -d "$HOME/.terminal-setup-backups/backup.XXXXXXXX")"
    printf 'Backups: %s\n' "$BACKUP_DIR"
  fi
}

install_link() {
  local source="$1" destination="$2" current
  mkdir -p "$(dirname "$destination")"
  if [[ -L "$destination" ]]; then
    current="$(readlink "$destination")"
    if [[ "$current" == "$source" ]]; then
      printf 'Already configured: %s\n' "$destination"
      return
    fi
  fi
  if [[ -e "$destination" || -L "$destination" ]]; then
    ensure_backup_dir
    local backup_name="$3"
    mv "$destination" "$BACKUP_DIR/$backup_name"
  fi
  ln -s "$source" "$destination"
  printf 'Linked: %s\n' "$destination"
}

install_key_repeat() {
  local domain="$1" key="$2" type="$3" target="$4" current="$5"
  ensure_backup_dir
  printf '%s %s %s\n' "$domain" "$key" "$current" >> "$BACKUP_DIR/macos-key-repeat.txt"
  if [[ "$target" == unset ]]; then
    defaults delete "$domain" "$key"
  else
    defaults write "$domain" "$key" "$type" "$target"
  fi
  printf 'Configured: %s %s = %s\n' "$domain" "$key" "$target"
}

install_link "$ROOT_DIR/zprofile" "$HOME/.zprofile" zprofile
install_link "$ROOT_DIR/zshrc" "$HOME/.zshrc" zshrc
install_link "$ROOT_DIR/config/starship.toml" "$CONFIG_DIR/starship.toml" starship.toml
install_link "$ROOT_DIR/config/lazygit/config.yml" "$CONFIG_DIR/lazygit/config.yml" lazygit.yml
install_link "$ROOT_DIR/vim/shared.vim" "$HOME/.vim/shared.vim" vim-shared.vim
install_link "$ROOT_DIR/vim/vimrc" "$HOME/.vimrc" vimrc
install_link "$ROOT_DIR/vim/ideavimrc" "$HOME/.ideavimrc" ideavimrc
# IdeaVim lacks filereadable(). Give :source an empty file on first install.
if [[ ! -e "$HOME/.ideavimrc.local" && ! -L "$HOME/.ideavimrc.local" ]]; then
  : >> "$HOME/.ideavimrc.local"
fi
if [[ "$(uname -s)" == Darwin ]]; then
  install_link "$ROOT_DIR/config/iterm2/server-profiles.json" \
    "$HOME/Library/Application Support/iTerm2/DynamicProfiles/janhaesen-servers.json" \
    iterm2-servers.json
  source "$ROOT_DIR/vim/macos-key-repeat.sh"
  for_each_key_repeat_change install_key_repeat
  if [[ -n "$BACKUP_DIR" && -f "$BACKUP_DIR/macos-key-repeat.txt" ]]; then
    printf 'Quit and reopen iTerm2, IntelliJ and any other affected apps to load the new keyboard settings.\n'
  fi
fi
printf 'Done. Start a new login shell to load the configuration.\n'
