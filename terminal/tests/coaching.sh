#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
work="$(mktemp -d "${TMPDIR:-/tmp}/coaching-test.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
export HOME="$work/test home"
export PATH="$root/tests/bin:$PATH"
[[ "$(command -v defaults)" == "$root/tests/bin/defaults" ]]
export XDG_CONFIG_HOME="$HOME/.config"
unset CODEX_HOME
setup="$root/coaching/setup.sh"
mkdir -p "$HOME" "$work/project"
cd "$work/project"
echo 'Existing project instructions' > AGENTS.md

expect_failure() {
  if "$@" >/dev/null 2>&1; then
    printf 'Unexpected success running %s\n' "$*" >&2
    exit 1
  fi
}

# Plain terminal setup and printing the guide must leave Codex alone.
"$root/install.sh" >/dev/null
"$setup" print | cmp - "$root/coaching/COACH.md"
expect_failure "$setup" status
expect_failure "$root/install.sh" --with-codex --invalid
[[ ! -e "$HOME/.codex" ]]

"$root/install.sh" --with-codex >/dev/null
file="$HOME/.codex/AGENTS.md"
[[ -f "$file" && ! -L "$file" ]]
tail -n +2 "$file" | cmp - "$root/coaching/COACH.md"
if command -v zsh >/dev/null 2>&1; then
  # Resolve the .zshrc symlink from an unrelated project without user plugins.
  env -i HOME="$HOME" ZDOTDIR="$HOME" PATH=/usr/bin:/bin TERM=dumb \
    "$(command -v zsh)" -ic 'coding-coach status >/dev/null && coding-coach' \
    </dev/null | cmp - "$root/coaching/COACH.md"
fi
"$setup" install >/dev/null
"$setup" status >/dev/null
"$setup" remove >/dev/null
[[ ! -e "$file" ]]

export CODEX_HOME="$HOME/custom codex"
file="$CODEX_HOME/AGENTS.md"
"$setup" install >/dev/null
echo 'Personal addition' >> "$file"
cp "$file" expected
expect_failure "$root/install.sh" --with-codex
expect_failure "$setup" remove
cmp expected "$file"

export CODEX_HOME="$HOME/.codex"
file="$CODEX_HOME/AGENTS.md"
echo 'Override' > "$CODEX_HOME/AGENTS.override.md"
expect_failure "$setup" install
[[ ! -e "$file" ]]
unlink "$CODEX_HOME/AGENTS.override.md"
ln -s "$work/missing" "$file"
expect_failure "$setup" install
expect_failure "$setup" remove
[[ -L "$file" && ! -e "$work/missing" ]]
[[ "$(cat AGENTS.md)" == 'Existing project instructions' ]]
echo 'Coaching tests passed.'
