#!/bin/bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Packages
pkg update -y
pkg install -y \
  curl git gh helix zellij lazygit yazi zoxide fzf ripgrep \
  starship bat difftastic git-delta eza fd openssh ttyd

# Antigravity CLI
curl -fsSL https://antigravity.google/cli/install.sh | bash

# Config files
mkdir -p "$HOME/.config"
cp -rv "$DOTFILES_DIR/.config/"* "$HOME/.config/"

# Shell init
grep -Fq "config/init.sh" "$HOME/.bashrc" 2>/dev/null || \
  echo "source \"$DOTFILES_DIR/config/init.sh\"" >> "$HOME/.bashrc"

# Git delta
git config --global core.pager "delta"
git config --global interactive.diffFilter "delta --color-only"
git config --global delta.navigate true
git config --global delta.side-by-side true
git config --global merge.conflictstyle zdiff3
