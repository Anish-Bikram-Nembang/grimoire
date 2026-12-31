#!/bin/bash
# Battery level for the tmux status bar. Prints nothing without a battery.

bat=/sys/class/power_supply/BAT0
[[ -r $bat/capacity ]] || exit 0

read -r level <"$bat/capacity"
read -r status <"$bat/status"

if [[ $status == Discharging ]]; then
    icons=($'\uf244' $'\uf243' $'\uf242' $'\uf241' $'\uf240') # empty to full
    icon=${icons[(level + 12) / 25]}
    if ((level <= 15)); then
        color=red
    elif ((level <= 30)); then
        color=yellow
    else
        color=default
    fi
else
    icon=$'\uf0e7' # bolt: on mains power
    color=green
fi

printf '#[fg=%s]%s %s%%#[default]' "$color" "$icon" "$level"
