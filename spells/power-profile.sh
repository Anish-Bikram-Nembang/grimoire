#!/bin/bash
# Set the power profile: power-saver, balanced or performance.
# Needs power-profiles-daemon, which lets a normal user switch without sudo.

notify() {
    timeout 1 notify-send -a power "Power profile" "$1" >/dev/null 2>&1 || true
}

case "$1" in
    power-saver | balanced | performance) ;;
    *)
        echo "usage: $(basename "$0") power-saver|balanced|performance" >&2
        exit 2
        ;;
esac

if ! command -v powerprofilesctl >/dev/null; then
    notify "power-profiles-daemon is not installed"
    exit 1
fi

if error=$(powerprofilesctl set "$1" 2>&1); then
    notify "$1"
else
    notify "Could not switch: ${error##*$'\n'}"
    exit 1
fi
