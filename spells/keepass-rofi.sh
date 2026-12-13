#!/bin/bash

DB_PATH="/home/nembang/passes.kdbx"

master_pass=$(echo "" | rofi -dmenu -password -p "Enter master password: ")
title=$(keepassxc-cli ls -R -f $DB_PATH <<< $master_pass | rofi -dmenu)
keepassxc-cli clip $DB_PATH $title <<< $master_pass


