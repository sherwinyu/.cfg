#!/bin/zsh
# Launch the installed, signed app with independent account and UI storage.
set -eu
umask 077

app_path=/Applications/ChatGPT.app
profile_root="$HOME/Library/Application Support/ChatGPT Profiles/Work"
codex_profile_home="$profile_root/codex"
electron_profile_home="$profile_root/app"

if [[ ! -x "$app_path/Contents/MacOS/ChatGPT" ]]; then
  print -u2 "ChatGPT is not installed at $app_path"
  exit 1
fi

mkdir -p "$codex_profile_home" "$electron_profile_home"
exec /usr/bin/open -n \
  --env "CODEX_HOME=$codex_profile_home" \
  --env "CODEX_ELECTRON_USER_DATA_PATH=$electron_profile_home" \
  "$app_path" --args "--user-data-dir=$electron_profile_home"
