#!/usr/bin/env bash
set -e

echo '[*] Make zsh the default shell ...'
chsh -s "$(command -v zsh)"

# Plugins (Oh My Zsh libs/plugins, extras) are declared in ~/.zshrc and
# downloaded by zinit on first shell start. Update them with:
#   zinit self-update && zinit update --all
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -d "${ZINIT_HOME}" ]]; then
    echo '[*] Install zinit ...'
    mkdir -p "$(dirname "${ZINIT_HOME}")"
    git clone --depth=1 https://github.com/zdharma-continuum/zinit.git "${ZINIT_HOME}"
else
    echo '[*] zinit already installed'
fi
