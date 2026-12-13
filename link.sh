#!/bin/bash

# current_directory=$(pwd)
# items=('nvim', 'kitty', 'hypr', 'tmux/tmux.conf', 'zsh/.zshrc', 'starship.toml', 'kanata', 'systemd/kanata.service', 'dunst')
# items_with_pwd=()
# declare -A configs=(
#     [spells]=items_with_pwd
#
#     )
ln -s ~/grimoire/nvim ~/.config/nvim
ln -s ~/grimoire/kitty ~/.config/kitty
ln -s ~/grimoire/hypr ~/.config/hypr
ln -s ~/grimoire/tmux/tmux.conf ~/.tmux.conf
ln -s ~/grimoire/zsh/.zshrc ~/.zshrc
ln -s ~/grimoire/starship.toml ~/.config/starship.toml
ln -s ~/grimoire/kanata ~/.config/kanata
ln -s ~/grimoire/systemd/kanata.service ~/.config/systemd/user/kanata.service
ln -s ~/grimoire/dunst ~/.config/dunst

