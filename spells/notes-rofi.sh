#!/bin/bash

BASE_DIR='/home/nembang/notes'

selection="$BASE_DIR"

strip_trailing_slash(){
    echo "${1%\/}"
}

has_trailing_slash(){
    [[ "$1" == */ ]]
}
while true; do
    choice=$(ls -p -A "$selection" | rofi -dmenu)
    [[ -z "$choice" ]] && exit
    selection="$(strip_trailing_slash "$selection")/$choice"
    if has_trailing_slash "$selection"; then
        mkdir -p "$selection"
    fi
    if [[ ! -d "$selection" ]]; then
        break
    fi
done


kitty nvim "$selection"



