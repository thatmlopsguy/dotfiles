# Dotfiles

My dotfiles and a list of software I use.

These are for my use mainly for setting up/backing up different computers.

Take anything you want, but at your own risk.

## How to install

The dotfiles are managed by `gnu stow`. Install [git](https://git-scm.com/) and [gnu stow](https://www.gnu.org/software/stow/).

Clone repo to a new machine

```bash
git clone https://github.com/thatmlopsguy/dotfiles.git ~/.dotfiles
```

Run `bootstrap.sh` to install the base tooling (zsh, zinit, mise, Homebrew, starship, Rust, uv).

```bash
export DOTFILES=~/.dotfiles
cd $DOTFILES
./bootstrap.sh
```

Then symlink the configs with `stow` via the `Makefile`:

```bash
make help                    # list targets
make check                   # dry run: report conflicts with existing files in $HOME
make stow                    # symlink every package into $HOME
make stow PACKAGES="git zsh" # only some packages
make restow                  # re-link and prune stale links
make unstow                  # remove the links
make lint                    # ShellCheck all scripts
```

`make stow` creates `~/.aws`, `~/.gnupg` and `~/.ssh` (mode `700`) first, so stow links
individual files into them instead of symlinking the whole directory into this repo.

tmux plugins are managed by [tpm](https://github.com/tmux-plugins/tpm); install it with
`./scripts/install-tpm.sh`, then press `prefix + I` inside tmux.

## Packages

Every top-level directory except `docs/`, `scripts/` and `wsl/` is a stow package whose
contents mirror `$HOME`. Files listed in a package's `.stow-local-ignore` are not linked.

| Package | Configures |
| --- | --- |
| `R` | R (`.Renviron`, `.Rprofile`) |
| `alacritty` | Alacritty terminal |
| `angular` | Angular CLI |
| `aria2` | aria2 downloader |
| `atuin` | atuin shell history |
| `aws` | AWS CLI config, aliases, Amazon Q MCP (credentials are not linked) |
| `azure` | Azure CLI config and aliases |
| `bash` | bash startup files, shared `.aliases`, `.exports`, `.functions` |
| `bat` | bat |
| `bigquery` | BigQuery `bq` CLI |
| `bin` | personal scripts in `~/.local/bin` |
| `btop` | btop |
| `bun` | Bun |
| `ccache` | ccache |
| `claude` | Claude Code settings |
| `composer` | PHP Composer |
| `curl` | curl |
| `dcv` | dcv |
| `devbox` | devbox global packages |
| `dig` | dig |
| `direnv` | direnv |
| `emacs` | Emacs |
| `fastfetch` | fastfetch |
| `fd` | fd ignore file |
| `gh` | GitHub CLI, gh-dash, gh-copilot |
| `git` | git config, global ignore/attributes, hooks, per-account includes |
| `gnupg` | GnuPG (`gpg.conf`, `gpg-agent.conf`, `dirmngr.conf`) |
| `grype` | grype |
| `hardeneks` | hardeneks |
| `hg` | Mercurial |
| `jj` | Jujutsu |
| `k9s` | k9s aliases and plugins |
| `kube` | kubectl color and kuberc |
| `latex` | latexmk |
| `lf` | lf file manager |
| `lfk` | lfk |
| `lsd` | lsd |
| `mise` | mise config, tasks and `.tool-versions` |
| `mozilla` | Firefox profile (`user.js`, `userChrome.css`) |
| `mpv` | mpv |
| `nano` | nano |
| `newsboat` | newsboat feeds and config |
| `newsraft` | newsraft feeds and config |
| `nix` | Nix |
| `npm` | npm (`.npmrc`, global modules dir) |
| `nuget` | NuGet |
| `pnpm` | pnpm |
| `powershell` | Windows PowerShell profile |
| `procs` | procs |
| `psql` | psql |
| `python` | pip, uv, `.pythonrc` (`requirements.txt` is not linked) |
| `ranger` | ranger |
| `ripgrep` | ripgrep |
| `rust` | Cargo |
| `screen` | GNU screen |
| `sesh` | sesh |
| `shell` | readline (`.inputrc`) |
| `shellcheck` | ShellCheck |
| `ssh` | nothing linked; holds `config` and `allowed_signers` for manual setup |
| `starship` | starship prompt |
| `stern` | stern |
| `superfile` | superfile |
| `syft` | syft |
| `temporal` | Tempo |
| `tmux` | tmux |
| `ubuntu` | Ubuntu insights consent |
| `viddy` | viddy |
| `vim` | Vim and color schemes |
| `vscode` | nothing linked; extension list and Windows settings sync scripts |
| `vscode-server` | VS Code server machine settings and MCP servers |
| `wget` | wget |
| `worktrunk` | worktrunk |
| `xorg` | X11 (`.Xresources`, `.xinitrc`, `.xsession`) |
| `yarn` | Yarn |
| `yazi` | yazi |
| `zathura` | zathura |
| `zed` | Zed |
| `zellij` | zellij |
| `zsh` | zsh startup files (zinit plugins, cached tool init) |

## Requirements

Set zsh as your login shell:

```sh
chsh -s $(which zsh)
```

A [Nerd Font](https://www.nerdfonts.com/) installed and enabled in your terminal (for example, try the FiraCode Nerd Font).

Visit `https://webinstall.dev/nerdfont` and follow the instructions to install the Nerd Font.

The configs (VS Code, alacritty) use `MesloLGS NF`. When using VS Code with WSL, the font must be installed on Windows; see [vscode/README.md](vscode/README.md#terminal-icons-eza-starship-etc).

## Utilities

This is a long list, so here is a table of content with tl;dr summaries:

- [starship](https://starship.rs/) - great cross shell prompt that requires no setup
- [fzf](https://github.com/junegunn/fzf) - general-purpose fuzzy search, integrated with:
  - `Ctrl-T` (files, bat/eza preview), `Alt-C` (cd, eza tree preview), `Ctrl-R` (history, `?` for full command), `**<Tab>` completion via fd
  - [fzf-tab](https://github.com/Aloxaf/fzf-tab) - zsh Tab completion through fzf with previews (`<`/`>` switch groups); `cd` uses native Zsh completion
  - git helpers: `fco` (checkout local/remote branch), `flog` (browse log with delta), `fadd` (stage files), `git cob`
  - `Ctrl-/` toggles the preview everywhere
- [lf](https://github.com/gokcehan/lf) - terminal file manager
- [yazi](https://github.com/sxyazi/yazi) - terminal file manager
- [tokei](https://github.com/XAMPPRocky/tokei) - count your code, quickly (replacement for cloc).
- [procs](https://github.com/dalance/procs) - modern replacement for ps written in Rust
- [tealdeer](https://github.com/dbrgn/tealdeer) - fast implementation of tldr in Rust
- [fd](https://github.com/sharkdp/fd)- like find but better
- [dust](https://github.com/bootandy/dust) - more intuitive version of du in rust
- [duf](https://github.com/muesli/duf) - a better 'df' alternative
- [lsd](https://github.com/lsd-rs/lsd) - next gen ls command
- [git delta](https://github.com/dandavison/delta) - diff viewer with syntax highlighting
- [ripgrep (rg)](https://github.com/BurntSushi/ripgrep) - like grep but better
- [dog](https://github.com/ogham/dog) - command-line DNS client
- [worktrunk](https://worktrunk.dev/) - git worktree management for parallel AI agent workflows

### Package Manager

- ~~[asdf](https://asdf-vm.com/) - multiple Runtime Version Manager~~
- [mise](https://mise.jdx.dev/) - tool to manage multiple versions of Rust
- [homebrew](https://brew.sh/) - package manager for macOS and Linux
- [devbox](https://www.jetify.com/devbox) - package manager using Nix
- ~~[eget](https://github.com/zyedidia/eget) - install executables from GitHub releases~~
- [fnm](https://github.com/Schniz/fnm) - fast Node Manager
- ~~[proto](https://moonrepo.dev/docs/proto) - version manager for all of your favorite programming languages~~

### System Monitoring Tools

- [fastfetch](https://github.com/fastfetch-cli/fastfetch) - neofetch like system information tool
- [htop](https://htop.dev/)
- [btop](https://github.com/aristocratos/btop)
- [nvitop](https://github.com/XuehaiPan/nvitop) - interactive NVIDIA-GPU process viewer
- [ctop](https://github.com/bcicen/ctop) and [lazydocker](https://github.com/jesseduffield/lazydocker) for Docker
- [ncdu](https://dev.yorhel.nl/ncdu) - disk usage analyzer
- [bottom](https://github.com/ClementTsang/bottom)
- [netwatch](https://github.com/matthart1983/netwatch) - terminal network traffic monitor

### Linters

- [shellcheck](https://github.com/koalaman/shellcheck) - shell script linter
- [hadolint](https://github.com/hadolint/hadolint) - Dockerfile linter
- [dockerfile-roast](https://github.com/immanuwell/dockerfile-roast) - Dockerfile linter
- [markdownlint](https://github.com/DavidAnson/markdownlint) - Markdown linter

See [superlinter](https://github.com/super-linter/super-linter) and [megalinter](https://github.com/oxsecurity/megalinter)

### Security & Compliance Tools

- [trivy](https://github.com/aquasecurity/trivy) - vulnerability scanner for containers and other artifacts
- [grype](https://github.com/anchore/grype) - vulnerability scanner for container images and filesystems
- [syft](https://github.com/anchore/syft) - generates SBOMs (Software Bill of Materials)
- [grant](https://github.com/anchore/grant) - license scanner for container images and filesystems

### DBA

- [dbeaver](https://dbeaver.io)
- [pgadmin](https://www.pgadmin.org)

## Software Development TUIs

- [lazydocker](https://github.com/jesseduffield/lazydocker) - terminal UI for Docker
- [lazygit](https://github.com/jesseduffield/lazygit) - terminal UI for Git
- [lazyworktree](https://chmouel.github.io/lazyworktree) - terminal UI for Git worktrees
- [k9s](https://k9scli.io/) & [lfk](https://github.com/janosmiko/lfk) - terminal UI for Kubernetes
- [vau](https://github.com/janosmiko/vau) - terminal UI for Hashicorp Vault

## References

Articles and other links that helped me create these dotfiles:

- [andrenbrandao/dotfiles](https://github.com/andrenbrandao/dotfiles/)
- [elithrar/dotfiles](https://github.com/elithrar/dotfiles/)
- [this-is-tobi/dotfiles](https://github.com/this-is-tobi/dotfiles)
- [Rust Utilities](https://rustutils.com/)
- [Terminal Trove](https://terminaltrove.com/list/) - terminal tools
- [Awesome Modern CLI](https://github.com/thegdsks/awesome-modern-cli) - awesome modern CLI tools
- [Terminal Guide](https://www.terminal.guide/)
