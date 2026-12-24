#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo 'Usage: ./terminal/coaching/setup.sh [print|install|status|remove]'
}

if (( $# > 1 )); then usage >&2; exit 2; fi
action="${1:-print}"
profile="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)/COACH.md"
case "$action" in
  print) cat "$profile"; exit ;;
  -h|--help) usage; exit ;;
  status|install|remove) ;;
  *) usage >&2; exit 2 ;;
esac

codex_dir="${CODEX_HOME:-$HOME/.codex}"
target="$codex_dir/AGENTS.md"
[[ "$codex_dir" == /* ]] || { echo 'CODEX_HOME must be absolute.' >&2; exit 2; }
[[ -s "$profile" ]] || { echo 'Missing coaching preferences.' >&2; exit 1; }

# Keep the original marker so existing installations are recognized byte for byte.
snapshot() {
  echo '<!-- Personal coaching preferences installed by coaching/setup -->'
  cat "$profile"
}

if [[ "$action" != remove && -s "$codex_dir/AGENTS.override.md" ]]; then
  echo 'A personal AGENTS.override.md takes priority. No files changed.' >&2
  exit 1
fi

if [[ -e "$target" || -L "$target" ]]; then
  if [[ -L "$target" || ! -f "$target" ]] || ! snapshot | cmp -s - "$target"; then
    printf 'Existing or edited instructions left untouched. Review %s manually.\n' "$target" >&2
    exit 1
  fi
  if [[ "$action" == remove ]]; then
    unlink "$target"
    printf 'Removed the unchanged coaching snapshot from %s\n' "$target"
  else
    printf 'Codex coaching is up to date at %s\n' "$target"
  fi
elif [[ "$action" == install ]]; then
  umask 077
  mkdir -p "$codex_dir"
  set -o noclobber
  snapshot > "$target"
  printf 'Installed at %s. Start a new Codex session.\n' "$target"
else
  printf 'No coaching snapshot at %s\n' "$target"
  if [[ "$action" == status ]]; then exit 1; fi
fi
