#
# ~/.zshrc
#
set +H

# To profile startup: ZSH_PROFILE_STARTUP=1 zsh -i -c exit
if [ -n "${ZSH_PROFILE_STARTUP:+x}" ]; then
  zmodload zsh/zprof
fi

# ------------------------------------------------------------------------------
# zinit (https://github.com/zdharma-continuum/zinit)
# Plugins load in "turbo" mode (wait), i.e. right after the first prompt is
# drawn, so they don't block startup. Update with: zinit self-update && zinit update
# ------------------------------------------------------------------------------
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -f "$ZINIT_HOME/zinit.zsh" ]]; then
  print -P "%F{33}Installing zinit...%f"
  command mkdir -p "${ZINIT_HOME:h}"
  command git clone --depth=1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
# Preset so zinit doesn't probe $commands[eza/exa/tree] (forces a full PATH scan)
typeset -gA ZINIT
ZINIT[LIST_COMMAND]='eza --color=always --tree --icons -L3'
# zinit runs `hash -f` on load, eagerly scanning every PATH dir (~170ms with the
# /mnt/c Windows dirs on WSL); skip it, zsh fills the command hash lazily anyway.
hash() { [[ "$1" == -f && $# -eq 1 ]] || builtin hash "$@"; }
source "$ZINIT_HOME/zinit.zsh"
unfunction hash

# Oh My Zsh libs/plugins are loaded as zinit snippets (OMZL::/OMZP::) and expect these
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/omz"
ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-${ZSH_VERSION}"
[[ -d "$ZSH_CACHE_DIR/completions" ]] || command mkdir -p "$ZSH_CACHE_DIR/completions"
fpath=("$ZSH_CACHE_DIR/completions" $fpath)
autoload -Uz is-at-least
# starship draws the prompt, so OMZ's async git prompt handlers aren't needed
zstyle ':omz:alpha:lib:git' async-prompt no

# compinit -C (no security audit/rescan; slow on WSL due to /mnt/c in PATH),
# with a full check at most once a day. Force a rebuild: rm "$ZSH_COMPDUMP"
_zinit_compinit() {
  setopt local_options extended_glob
  autoload -Uz compinit
  if [[ -n ${ZSH_COMPDUMP}(#qN.mh-20) ]]; then
    compinit -C -d "$ZSH_COMPDUMP"
  else
    compinit -i -d "$ZSH_COMPDUMP"
    command touch "$ZSH_COMPDUMP"
  fi
  zicdreplay -q
}

# fzf-tab: replace the completion menu with fzf. It must load after compinit, and
# the zstyles are set in atload so they override OMZL::completion (menu select).
_fzf_tab_setup() {
  zstyle ':completion:*' menu no
  zstyle ':completion:*:*:*:*:*' menu no
  zstyle ':completion:*:descriptions' format '[%d]'
  zstyle ':completion:*:git-checkout:*' sort false
  zstyle ':fzf-tab:*' switch-group '<' '>'
  zstyle ':fzf-tab:*' fzf-flags --bind=ctrl-/:toggle-preview
  zstyle ':fzf-tab:complete:(z|pushd|eza|ls|ll|la|lt):*' fzf-preview \
    'eza -1 --all --color=always --icons=always $realpath'
  zstyle ':fzf-tab:complete:(cat|bat|less|vim|nvim|nano|code|cp|mv|rm|source|.):*' fzf-preview \
    '[[ -d $realpath ]] && eza -1 --all --color=always --icons=always $realpath || bat --color=always --style=numbers --line-range :200 $realpath 2>/dev/null'
  zstyle ':fzf-tab:complete:git-(add|diff|restore):*' fzf-preview \
    'git diff --color=always -- $word | delta --width=$FZF_PREVIEW_COLUMNS'
  zstyle ':fzf-tab:complete:git-(checkout|switch|log):*' fzf-preview \
    'git log --graph --color=always --format="%C(auto)%h%d %s %C(green)(%cr)" -n 50 $word'
  zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-preview \
    '[[ $group == "[process ID]" ]] && ps --pid=$word -o cmd --no-headers -w -w'
  zstyle ':fzf-tab:complete:(kill|ps):argument-rest' fzf-flags --preview-window=down:3:wrap
  zstyle ':fzf-tab:complete:(-parameter-|-brace-parameter-|export|unset|expand):*' fzf-preview \
    'echo ${(P)word}'

  zle -N _fzf_tab_or_native_cd_complete
  bindkey -M emacs '^I' _fzf_tab_or_native_cd_complete
  bindkey -M viins '^I' _fzf_tab_or_native_cd_complete
}

# Keep cd completion in the native Zsh menu; fzf-tab hooks and menu styles must be off while it runs.
_fzf_tab_or_native_cd_complete() {
  local -a words=(${(z)LBUFFER})
  if [[ $words[1] != cd ]]; then
    zle fzf-tab-complete
    return
  fi

  local ret=0
  disable-fzf-tab
  zstyle ':completion:*' menu select
  zstyle ':completion:*:*:*:*:*' menu select
  {
    zle menu-select || ret=$?
  } always {
    zstyle ':completion:*' menu no
    zstyle ':completion:*:*:*:*:*' menu no
    enable-fzf-tab
    bindkey -M emacs '^I' _fzf_tab_or_native_cd_complete
    bindkey -M viins '^I' _fzf_tab_or_native_cd_complete
  }
  return ret
}

# Needed before the first prompt (history is read right after .zshrc)
zinit for \
  OMZL::history.zsh \
  OMZL::key-bindings.zsh

zinit wait lucid for \
  OMZL::clipboard.zsh \
  OMZL::completion.zsh \
  OMZL::directories.zsh \
  OMZL::functions.zsh \
  OMZL::git.zsh \
  OMZL::grep.zsh \
  OMZL::misc.zsh \
  OMZL::theme-and-appearance.zsh \
  OMZP::git \
  OMZP::gh \
  OMZP::docker \
  OMZP::docker-compose \
  OMZP::kubectl \
  OMZP::history \
  OMZP::mise \
  atload'_zinit_compinit; [[ -f ~/.aliases ]] && source ~/.aliases' \
    zdharma-continuum/null \
  atload'_fzf_tab_setup' \
    Aloxaf/fzf-tab

# Optional plugins (uncomment to enable)
# zinit wait lucid for \
#   sunlei/zsh-ssh \
#   MichaelAquilina/zsh-autoswitch-virtualenv \
#   atload'_zsh_autosuggest_start' zsh-users/zsh-autosuggestions \
#   zdharma-continuum/fast-syntax-highlighting

# ------------------------------------------------------------------------------
# User configuration
# ------------------------------------------------------------------------------
# ~/.aliases is sourced after the turbo plugins above so its aliases take precedence

if [ -f ~/.exports ]; then
    . ~/.exports
fi

if [ -f ~/.functions ]; then
    . ~/.functions
fi

# # Initialize tools
# Source the output of `<cmd> <args...>`, cached in ~/.cache/zsh/init. The cache is
# regenerated when the binary is upgraded (newer mtime or different resolved path,
# e.g. a new nix store path). Clear it with: rm -rf ~/.cache/zsh/init
_cached_eval() {
  local name="$1" bin
  # whence -p avoids $commands, which would re-hash every PATH dir (slow /mnt/c on WSL)
  bin="$(whence -p "$2")" || return 0
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/init/${name}.zsh"
  local stamp="# ${bin:A}" first=""
  [[ -r "$cache" ]] && IFS= read -r first < "$cache"
  if [[ "$first" != "$stamp" || "$bin" -nt "$cache" ]]; then
    mkdir -p "${cache:h}"
    { print -r -- "$stamp"; "$bin" "${@:3}" } >| "$cache" 2>/dev/null || return 1
  fi
  source "$cache"
}

# fzf key bindings (Ctrl-T, Ctrl-R, Alt-C) and `**<TAB>` completion
_cached_eval fzf fzf --zsh

# starship
_cached_eval starship starship init zsh

# homebrew (Linux, Apple Silicon, Intel macOS)
for _brew in /home/linuxbrew/.linuxbrew/bin/brew /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x "$_brew" ]]; then
    _cached_eval brew "$_brew" shellenv
    break
  fi
done
unset _brew

# zoxide
_cached_eval zoxide zoxide init zsh

# Load Angular CLI autocompletion.
#source <(ng completion script)

# direnv
_cached_eval direnv direnv hook zsh

# kubectl and mise are loaded via zinit (OMZP::kubectl, OMZP::mise)

# fnm (not cached: its output contains a per-shell FNM_MULTISHELL_PATH)
if command -v fnm &> /dev/null; then
    eval "$(fnm env --use-on-cd --shell zsh)"
fi

# worktrunk
_cached_eval worktrunk wt config shell init zsh

unfunction _cached_eval

# Finish the profiler and print the results
if [ -n "${ZSH_PROFILE_STARTUP:+x}" ]; then
  zprof
fi
