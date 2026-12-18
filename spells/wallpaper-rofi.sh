#!/bin/bash

WAllPAPER_PATH=/home/nembang/wallpapers

selection=$(ls -A -p "$WAllPAPER_PATH" | rofi -dmenu)
awww img "$WAllPAPER_PATH/$selection"
