#
# ~/.zshenv
#

# keep PATH entries unique
typeset -U path PATH

# rustup
. "$HOME/.cargo/env"

# devbox global packages (static instead of `devbox global shellenv` for fast startup;
# set here so non-interactive shells such as VS Code / Copilot agents also see them)
path=("$HOME/.local/share/devbox/global/default/.devbox/nix/profile/default/bin" $path)
