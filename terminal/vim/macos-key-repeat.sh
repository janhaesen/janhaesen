# Call the supplied function with domain, key, type, target and prior value.
for_each_key_repeat_change() {
  local on_change="$1" domain key type target current
  while read -r domain key type target; do
    current="$(defaults read "$domain" "$key" 2>/dev/null)" || current=unset
    if [[ "$type" == -bool ]]; then
      # defaults prints a false boolean as 0.
      [[ "$current" == 0 ]] && continue
    elif [[ "$current" =~ ^[0-9]+$ ]] && (( 10#$current <= target )); then
      # Smaller values mean faster repetition. Keep faster custom settings.
      continue
    fi
    "$on_change" "$domain" "$key" "$type" "$target" "$current"
  done <<'PREFERENCES'
com.jetbrains.intellij ApplePressAndHoldEnabled -bool false
-g ApplePressAndHoldEnabled -bool false
-g KeyRepeat -int 2
-g InitialKeyRepeat -int 20
PREFERENCES
}
