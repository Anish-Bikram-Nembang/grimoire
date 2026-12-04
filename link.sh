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
rm -f ~/.config/kanata
ln -s ~/grimoire/kanata ~/.config/kanata
rm -f ~/.config/systemd/user/kanata.service
rm -f ~/.config/systemd/user/kanata-left.service
rm -f ~/.config/systemd/user/kanata-right.service
ln -s ~/grimoire/systemd/kanata-left.service ~/.config/systemd/user/kanata-left.service
ln -s ~/grimoire/systemd/kanata-right.service ~/.config/systemd/user/kanata-right.service
