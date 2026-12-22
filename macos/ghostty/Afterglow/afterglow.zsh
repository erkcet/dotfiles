# Keep the normal Oh My Zsh Git integration, including its async branch lookup.
setopt prompt_subst
ZSH_THEME_GIT_PROMPT_PREFIX=' %F{8}╱%f %F{5} '
ZSH_THEME_GIT_PROMPT_SUFFIX='%f'
ZSH_THEME_GIT_PROMPT_CLEAN=''
ZSH_THEME_GIT_PROMPT_DIRTY=' %F{3}●'
PROMPT='%F{3}%f  %B%F{6}%3~%f%b'
if (( $+functions[git_prompt_info] )); then PROMPT+='$(git_prompt_info)'; fi
PROMPT+=' %(?.%F{2}❯.%F{1}✕ %? ❯)%f '
RPROMPT='%F{8}%D{%H:%M}%f'
# Count only time spent running a command, excluding time editing it.
zmodload zsh/datetime
autoload -Uz add-zsh-hook
_afterglow_start() { typeset -gi _afterglow_began=$EPOCHSECONDS }
_afterglow_finish() {
  local -i elapsed=$(( EPOCHSECONDS - ${_afterglow_began:-EPOCHSECONDS} ))
  unset _afterglow_began
  RPROMPT='%F{8}%D{%H:%M}%f'
  if (( elapsed >= 3 )); then RPROMPT="%F{3}${elapsed}s  %f$RPROMPT"; fi
}
add-zsh-hook preexec _afterglow_start
add-zsh-hook precmd _afterglow_finish

# 'afterglow' redraws the system card on demand. Use only local system readings.
afterglow() {
  emulate -L zsh
  if (( COLUMNS < 103 || LINES < 23 )); then
    (( COLUMNS >= 34 )) && print -P '%F{3}◢%F{1}◢%F{5}◢%f  %B%F{7}AFTERGLOW%b%f  %F{8}·  %m%f'
    return 0
  fi
  local -a ridge name info
  local chip ram os
  ridge=("${(@f)$(<"$_afterglow_root/ridge.ans")}")
  name=("${(@f)$(<"$_afterglow_root/name.ans")}")
  chip=$(/usr/sbin/sysctl -n machdep.cpu.brand_string 2>/dev/null)
  ram=$(/usr/sbin/sysctl -n hw.memsize 2>/dev/null)
  os=$(/usr/bin/sw_vers -productVersion)
  if [[ $ram == <-> ]]; then ram="$(( ram / 1073741824 )) GB"; else ram=''; fi
  info[6]=$(print -P '%F{5}A F T E R G L O W%f   %F{8}╱   %f%F{7}%m%f')
  info[8]=$(print -P "%F{3}  %F{8}Chip     %F{7}${chip:-Apple}  %F{8}·  %F{7}$ram%f")
  info[9]=$(print -P "%F{1}  %F{8}System   %F{7}macOS $os%f")
  info[10]=$(print -P "%F{5}  %F{8}Shell    %F{7}zsh $ZSH_VERSION  %F{8}·  %F{7}Ghostty%f")
  info[11]=$(print -P '%F{6}  %F{8}Today    %F{7}%D{%a, %d %b %Y}%f')
  info[13]=$(print -P '%F{3}━━━ %F{1}━━━ %F{5}━━━ %F{4}━━━ %F{6}━━━ %F{2}━━━%f')
  local -i row
  print
  for row in {1..14}; do
    print -r -- "  ${ridge[row]}    ${name[row]:-${info[row]}}"
  done
  print
}
[[ -t 1 ]] && afterglow
