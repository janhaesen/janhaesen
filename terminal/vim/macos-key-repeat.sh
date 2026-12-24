# Call the supplied function with domain, key, type, target and prior value.
for_each_key_repeat_change() {
  local on_change="$1" domain key type target current
  while read -r domain key type target; do
    current="$(defaults read "$domain" "$key" 2>/dev/null)" || current=unset
    if [[ "$type" == -bool ]]; then
      # defaults reads booleans as 1 or 0.
      case "$target:$current" in
        true:1|false:0) continue ;;
      esac
    elif [[ "$current" =~ ^[0-9]+$ ]] && (( 10#$current <= target )); then
      # Smaller values mean faster repetition. Keep faster custom settings.
      continue
    fi
    "$on_change" "$domain" "$key" "$type" "$target" "$current"
  done <<'PREFERENCES'
com.googlecode.iterm2 ApplePressAndHoldEnabled -bool false
com.jetbrains.intellij ApplePressAndHoldEnabled -bool false
-g ApplePressAndHoldEnabled -bool true
-g KeyRepeat -int 2
-g InitialKeyRepeat -int 20
PREFERENCES
}
