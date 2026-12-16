#!/usr/bin/env bash

echo "synchronising neovim configuration..."
rm -rf ~/.config/nvim
cp -r .config/nvim ~/.config/nvim

echo "synchronising tmux configuration..."
rm -rf ~/.config/tmux
cp -r .config/tmux ~/.config/tmux
