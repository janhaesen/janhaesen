# Call the supplied function with domain, key, type, target and prior value.
for_each_key_repeat_change() {
  local on_change="$1" domain key type target current
  while read -r domain key type target; do
    current="$(defaults read "$domain" "$key" 2>/dev/null)" || current=unset
    if [[ "$type" == -bool ]]; then
      # An explicit global true can interfere with per-app repeat on macOS.
      # Keep the global key absent and pin false only in the two Vim hosts.
      case "$target:$current" in
        unset:unset|false:0) continue ;;
      esac
    elif [[ "$current" =~ ^[0-9]+$ ]] && (( 10#$current <= target )); then
      # Smaller values mean faster repetition. Keep faster custom settings.
      continue
    fi
    "$on_change" "$domain" "$key" "$type" "$target" "$current"
  done <<'PREFERENCES'
-g ApplePressAndHoldEnabled -bool unset
com.googlecode.iterm2 ApplePressAndHoldEnabled -bool false
com.jetbrains.intellij ApplePressAndHoldEnabled -bool false
-g KeyRepeat -int 2
-g InitialKeyRepeat -int 20
PREFERENCES
}
