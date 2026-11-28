#!/bin/bash
rm ~/.config/nvim
rm ~/.config/hypr
rm ~/.config/kitty
ln -s ~/grimoire/nvim ~/.config/nvim
ln -s ~/grimoire/kitty ~/.config/kitty
ln -s ~/grimoire/hypr ~/.config/hypr
ln -s ~/grimoire/tmux/tmux.conf ~/.tmux.conf
ln -s ~/grimoire/zsh/.zshrc ~/.zshrc
ln -s ~/grimoire/starship.toml ~/.config/starship.toml
