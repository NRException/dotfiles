#!/usr/bin/env bash

echo "this script will import all repo assets to your home directory"

read -r -p "do you want to continue? [y/N]: " response

if [[ "$response" =~ ^[Yy]$ ]]; then
    echo "synchronising neovim configuration..."
    rm -rfv ~/.config/nvim
    cp -rv .config/nvim ~/.config/nvim

    echo "synchronising tmux configuration..."
    rm -rfv ~/.config/tmux
    cp -rv .config/tmux ~/.config/tmux
else
    echo "Aborted."
    exit 0
fi
