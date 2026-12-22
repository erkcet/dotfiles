#!/bin/bash
# Exercise first install, upgrades and rollback in an isolated home with spaces.
set -euo pipefail
cd "$(dirname "$0")/.."
sandbox=$(mktemp -d)
trap 'rm -rf "$sandbox"' EXIT
export HOME="$sandbox/Test Home"
base="$HOME/Library/Application Support/com.mitchellh.ghostty"
mkdir -p "$HOME"
echo 'alias test_dotfiles="echo ready"' > "$HOME/.zshrc"
cp "$HOME/.zshrc" "$sandbox/expected"
install_profile() {
  ./install.sh "$@" > "$sandbox/log"
  snapshot=$(awk '/--restore/ {print $NF}' "$sandbox/log")
  [[ -f "$base/Afterglow-backups/$snapshot/complete" ]]
}

AFTERGLOW_NAME=GLOW install_profile
first=$snapshot
grep -Fx "env = ZDOTDIR=$base/Afterglow" "$base/config.ghostty"
cp "$base/Afterglow/name.ans" "$sandbox/glow"
# Test a real login shell with the custom profile and a normal user alias.
ZDOTDIR="$base/Afterglow" /bin/zsh -lic '
  [[ $+aliases[test_dotfiles] == 1 && $HISTFILE == "$HOME/.zsh_history" && -z $ZDOTDIR ]] || exit 1
  [[ $PROMPT == *❯* ]] || exit 1
  COLUMNS=110 LINES=60 afterglow > "$HOME/full"
  COLUMNS=50 LINES=20 afterglow > "$HOME/compact"
'
grep -q 'A F T E R G L O W' "$HOME/full"
grep -q 'AFTERGLOW' "$HOME/compact"
AFTERGLOW_NAME=NOVA install_profile
if cmp -s "$base/Afterglow/name.ans" "$sandbox/glow"; then exit 1; fi
install_profile --restore "$snapshot"
cmp "$base/Afterglow/name.ans" "$sandbox/glow"
install_profile --restore "$first"
[[ ! -e "$base/config.ghostty" && ! -e "$base/Afterglow" ]]
# Preserve both a symlink and custom content through a complete round trip.
ln -s "$sandbox/expected" "$base/config.ghostty"
mkdir "$base/Afterglow"
echo original > "$base/Afterglow/custom"
install_profile
install_profile --restore "$snapshot"
[[ $(readlink "$base/config.ghostty") == "$sandbox/expected" ]]
grep -qx original "$base/Afterglow/custom"
cmp "$HOME/.zshrc" "$sandbox/expected"
if ./install.sh --restore ../invalid 2>/dev/null; then exit 1; fi
# Simulate failure after moving the artwork but before the new config lands.
mkdir "$sandbox/bin"
cat > "$sandbox/bin/mv" <<'MOCK'
#!/bin/bash
if [[ "$1" == */.installing/config.ghostty ]]; then exit 1; fi
exec /bin/mv "$@"
MOCK
chmod +x "$sandbox/bin/mv"
if PATH="$sandbox/bin:$PATH" ./install.sh > "$sandbox/failure.log"; then exit 1; fi
[[ $(readlink "$base/config.ghostty") == "$sandbox/expected" ]]
grep -qx original "$base/Afterglow/custom"
echo "Passed installation, prompt, layout, update, restore and isolation checks."
