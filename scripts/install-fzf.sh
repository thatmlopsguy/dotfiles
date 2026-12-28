#!/usr/bin/env bash
set -e

# Install the fzf binary only (normally provided by devbox global). Shell
# integration comes from `fzf --zsh` / `fzf --bash` in ~/.zshrc / ~/.bashrc,
# so the installer must not generate ~/.fzf.* or edit the rc files.
if [[ ! -d "$HOME/.fzf" ]]; then
  git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
fi
"$HOME/.fzf/install" --bin
mkdir -p "$HOME/.local/bin"
ln -sf "$HOME/.fzf/bin/fzf" "$HOME/.local/bin/fzf"
