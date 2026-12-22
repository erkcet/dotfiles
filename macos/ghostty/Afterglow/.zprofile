# Preserve the normal login environment before the interactive prompt loads.
if [[ -r "$HOME/.zprofile" ]]; then source "$HOME/.zprofile"; fi
