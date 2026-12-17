# vi mode first, so later bindings aren't overridden
bindkey -v
export KEYTIMEOUT=1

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

# must be last
source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
