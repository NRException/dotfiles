#!/usr/bin/env bash

echo "this script will import all home dir assets to your repo"
echo "ensure all scripts imported are actually needed"

read -r -p "do you want to continue? [y/N]: " response

if [[ "$response" =~ ^[Yy]$ ]]; then
    echo "synchronising neovim configuration..."
    cp -rv ~/.config/nvim .config/nvim 

    echo "synchronising tmux configuration..."
    cp -rv ~/.config/tmux .config/tmux
else
    echo "Aborted."
    exit 0
fi
