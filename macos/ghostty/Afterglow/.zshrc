# Restore the usual dotfile location before Oh My Zsh sets history and cache paths.
typeset -g _afterglow_root="${${(%):-%x}:A:h}"
unset ZDOTDIR
# macOS already chose a history path in /etc/zshrc. Restore the normal one.
HISTFILE="$HOME/.zsh_history"
if [[ -r "$HOME/.zshrc" ]]; then source "$HOME/.zshrc"; fi
if [[ -r "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration" ]]; then
  source "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration"
fi
source "$_afterglow_root/afterglow.zsh"
