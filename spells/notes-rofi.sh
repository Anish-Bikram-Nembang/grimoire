#!/bin/bash

BASE_DIR='/home/nembang/notes'

selection="$BASE_DIR"

while [ -d "$selection" ]; do
    choice=$(ls -A "$selection" | rofi -dmenu)
    [[ -z "$choice" ]] && exit
    selection="$selection/$choice"
done

kitty nvim "$selection"


