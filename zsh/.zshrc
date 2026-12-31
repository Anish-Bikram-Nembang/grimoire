# Emacs keybindings
bindkey -e

export EDITOR=nvim
export VISUAL=nvim

# colors
autoload -U colors && colors
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias bi='cat /sys/class/power_supply/BAT0/capacity'
# completion, with colored menus
autoload -Uz compinit && compinit
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# history
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE

# fzf: Ctrl-R history, Ctrl-T files, Alt-C directories
source <(fzf --zsh)

# zoxide
eval "$(zoxide init zsh)"

# autosuggestions
source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# prompt
eval "$(starship init zsh)"

export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
export PATH="$PATH:/home/nembang/.local/bin"

# Open the current prompt in nvim. zsh leaves this unbound by default.
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M emacs '^X^E' edit-command-line
bindkey -M emacs '^X^e' edit-command-line

# Emacs mark, then copy the highlighted command-line region to the clipboard.
zle_highlight+=(region:standout)

copy-zle-region-to-clipboard() {
  local text
  if (( REGION_ACTIVE )); then
    if (( MARK > CURSOR )); then
      text=${BUFFER[$((CURSOR + 1)),$MARK]}
    elif (( CURSOR > MARK )); then
      text=${BUFFER[$((MARK + 1)),$CURSOR]}
    fi
    if [[ -n $text ]]; then
      print -rn -- "$text" | wl-copy --type text/plain
    fi
    zle set-mark-command -n -1
  fi
}
zle -N copy-zle-region-to-clipboard
bindkey -M emacs '^ ' set-mark-command

# Kitty reports distinct Ctrl/Alt chords only while its keyboard protocol is on.
# Turn that on for an active region so Ctrl+Shift+C can reach zsh.
typeset -g _KITTY_KBD=0

_kitty_kbd_push() {
  [[ $TERM == xterm-kitty ]] || return
  (( _KITTY_KBD )) && return
  print -n -- $'\e[>1u'
  _KITTY_KBD=1
}

_kitty_kbd_pop() {
  (( _KITTY_KBD )) || return
  print -n -- $'\e[<u'
  _KITTY_KBD=0
}

_kitty_region_protocol() {
  if (( REGION_ACTIVE )); then
    _kitty_kbd_push
  else
    _kitty_kbd_pop
  fi
  return 0
}

autoload -Uz add-zle-hook-widget
add-zle-hook-widget line-pre-redraw _kitty_region_protocol
add-zle-hook-widget line-finish _kitty_kbd_pop

# must be last among plugins that wrap widgets
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# While the keyboard protocol is on, Ctrl/Alt arrive as CSI u sequences.
_bind_emacs_widget_to_csi() {
  emulate -L zsh
  local spec=$1 csi=$2 line widget
  line=$(bindkey -M emacs -- "$spec")
  widget=${line##* }
  [[ -n $widget && $widget != undefined-key ]] || return
  bindkey -M emacs -- "$csi" "$widget"
}

_bind_kitty_csi_aliases() {
  emulate -L zsh
  local i key line widget code mod
  _bind_emacs_widget_to_csi $'^@' $'\e[32;5u'
  bindkey -M emacs -- $'\e[99;5u' send-break
  bindkey -M emacs -- $'\e[99;6u' copy-zle-region-to-clipboard
  bindkey -M emacs -- $'\e[27u' send-break

  for i in {1..26}; do
    _bind_emacs_widget_to_csi "^$(printf '%b' "\\$(printf '%03o' $((64 + i)))")" $'\e['"$((96 + i))"';5u'
  done

  # Alt+key. Kitty reports the unshifted key, so Alt+F is CSI 102;4u.
  for key in {a..z} {A..Z} . , / - = _; do
    line=$(bindkey -M emacs "^[$key")
    widget=${line##* }
    [[ -n $widget && $widget != undefined-key ]] || continue
    if [[ $key == [[:upper:]] ]]; then
      code=$(printf '%d' "'${(L)key}")
      mod=4
    else
      code=$(printf '%d' "'$key")
      mod=3
    fi
    bindkey -M emacs -- $'\e['"${code};${mod}u" "$widget"
  done

  for key in H h '?'; do
    line=$(bindkey -M emacs "^[^$key")
    [[ $key == '?' ]] && line=$(bindkey -M emacs "^[^?")
    widget=${line##* }
    [[ -n $widget && $widget != undefined-key ]] || continue
    if [[ $key == '?' ]]; then
      code=127
    else
      code=104
    fi
    bindkey -M emacs -- $'\e['"${code};7u" "$widget"
  done
}
_bind_kitty_csi_aliases
_bind_emacs_widget_to_csi '^J' $'\e[106;5u'
