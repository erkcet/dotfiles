#!/bin/bash
# Install only the Ghostty profile. No sudo, shell replacement or package downloads.
set -euo pipefail
umask 077
root=$(cd "$(dirname "$0")" && pwd -P)
base="${HOME:?}/Library/Application Support/com.mitchellh.ghostty"
ghostty=/Applications/Ghostty.app/Contents/MacOS/ghostty
[[ $(uname -s) == Darwin ]] || { echo "Afterglow requires macOS." >&2; exit 1; }

# Keep each previous pair together, even if only one of the two paths existed.
items=(Afterglow config.ghostty)
exists() { [[ -e "$1" || -L "$1" ]]; }
case "${1:-}" in
  --restore)
    [[ $# == 2 && "$2" =~ ^snapshot-[A-Za-z0-9]+$ ]] || { echo "Supply the snapshot name." >&2; exit 2; }
    previous="$base/Afterglow-backups/$2"
    [[ -f "$previous/complete" ]] || { echo "Snapshot missing or incomplete." >&2; exit 1; }
    ;;
  "")
    [[ $# == 0 ]] || exit 2
    [[ -x "$ghostty" ]] || { echo "Install Ghostty in /Applications first." >&2; exit 1; }
    ;;
  *) echo "Usage: ./install.sh [--restore snapshot-NAME]" >&2; exit 2 ;;
esac

mkdir -p "$base/Afterglow-backups"
# A lock prevents overlapping installs from mixing two snapshots.
lock="$base/Afterglow-backups/.installing"
mkdir "$lock" || { echo "Another installation is in progress." >&2; exit 1; }
saved=()
placed=()
finished=no
cleanup() {
  # Roll back only entries that this particular run moved or created.
  local rc=$? item
  trap - EXIT INT TERM HUP
  set +e
  if [[ $finished == no ]]; then
    for item in "${placed[@]:-}"; do
      [[ -n "$item" ]] && mv "$base/$item" "$lock/$item"
    done
    for item in "${saved[@]:-}"; do
      [[ -n "$item" ]] && mv "$snapshot/$item" "$base/$item"
    done
  fi
  # The staging directory was created above and holds only temporary copies.
  rm -rf "$lock"
  exit "$rc"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP

if [[ -n ${previous:-} ]]; then
  for item in "${items[@]}"; do
    if exists "$previous/$item"; then cp -RPp "$previous/$item" "$lock/$item"; fi
  done
else
  cp -R "$root/macos/ghostty/Afterglow" "$lock/"
  # Generate the personalized artwork on this Mac. Never write it to the checkout.
  label=${AFTERGLOW_NAME:-$(id -un)}
  printf '%s' "$label" | LC_ALL=C tr -cd 'A-Za-z' > "$lock/letters"
  LC_ALL=C awk -v label="$(cat "$lock/letters")" -f "$root/macos/wordmark.awk" > "$lock/Afterglow/name.ans"
  cp "$root/macos/ghostty/config.ghostty" "$lock/config.ghostty"
  printf '\nenv = ZDOTDIR=%s/Afterglow\n' "$base" >> "$lock/config.ghostty"
  # Validate all startup files before moving any existing user settings.
  for script in .zprofile .zshenv .zshrc afterglow.zsh; do
    /bin/zsh -fn "$lock/Afterglow/$script"
  done
  "$ghostty" +validate-config --config-file="$lock/config.ghostty"
fi

snapshot=$(mktemp -d "$base/Afterglow-backups/snapshot-XXXXXXXX")
for item in "${items[@]}"; do
  if exists "$base/$item"; then
    mv "$base/$item" "$snapshot/$item"
    saved+=("$item")
  fi
done
for item in "${items[@]}"; do
  if exists "$lock/$item"; then
    mv "$lock/$item" "$base/$item"
    placed+=("$item")
  fi
done
touch "$snapshot/complete"
finished=yes
echo "Ghostty profile updated. Relaunch Ghostty when your sessions are finished."
echo "To undo this change, run ./install.sh --restore ${snapshot##*/}"
