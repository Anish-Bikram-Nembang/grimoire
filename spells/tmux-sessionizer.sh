#!/bin/bash
# Pick a project and switch to its tmux session, creating it if needed.

shopt -s nullglob
dirs=("$HOME"/work/*/ "$HOME"/projects/*/ "$HOME/grimoire/")

dir=$(printf '%s\n' "${dirs[@]%/}" | fzf --prompt='project> ')
[[ -z "$dir" ]] && exit 0

# tmux does not allow dots or colons in session names
name=$(basename "$dir" | tr '.:' '__')

if ! tmux has-session -t "=$name" 2>/dev/null; then
    tmux new-session -d -s "$name" -c "$dir"
fi

if [[ -n "$TMUX" ]]; then
    tmux switch-client -t "=$name"
else
    tmux attach-session -t "=$name"
fi
