# AGENTS.md - Agent Coding Guidelines for This Repository

This repository contains dotfiles managed by GNU Stow. It primarily consists of configuration files and shell scripts for various tools.

## Repository Structure

```sh
.dotfiles/
├── bootstrap.sh           # Installs base tooling (zsh, zinit, mise, brew, ...)
├── Makefile               # stow/restow/unstow/check/lint targets
├── .github/workflows/     # CI: ShellCheck + stow conflict check
├── scripts/               # Installation scripts (not a stow package)
├── docs/                  # Notes (not a stow package)
├── wsl/                   # /etc files for WSL, copied manually (not a stow package)
├── zsh/                   # Zsh configuration
├── bash/                  # Bash configuration
├── git/                   # Git configuration
├── tmux/                  # Tmux configuration
├── vscode/                # VS Code settings
├── shellcheck/            # ShellCheck configuration
└── [toolname]/            # Other tool configurations
```

## Build/Lint/Test Commands

### Main Setup Command

```bash
# Install base tooling
./bootstrap.sh

# Symlink all packages, or only some
make stow
make stow PACKAGES="git tmux zsh bin"
```

### Shell Script Linting

```sh
# Lint every bash/sh script in the repo (same as CI)
make lint

# Lint a single script with the project's settings
shellcheck --enable=quote-safe-variables script.sh
```

### Individual Script Installation

```sh
# Each script can be run directly
./scripts/install-homebrew.sh
./scripts/install-zsh-tools.sh
./scripts/install-starship.sh
# etc.
```

## Code Style Guidelines

### Shell Scripts (bash/zsh)

**Shebang**

- Use `#!/usr/bin/env bash` for bash scripts
- Use `#!/bin/bash` is also acceptable for portability

**ShellCheck Compliance**

- All shell scripts should pass ShellCheck with `enable=quote-safe-variables`
- Always quote variables: `"$VAR"` not `$VAR`
- Use `[[ ]]` for conditionals instead of `[ ]`

**Variable Naming**

- UPPERCASE for environment variables and constants: `DOTFILES`, `STOW_FOLDERS`
- lowercase for local variables: `folder`, `install_path`
- Use descriptive names: `SCRIPT_DIR` not `SD`

**Functions**

```sh
# Define functions like this:
install_package() {
    local package="$1"
    echo "[*] Installing $package..."
    brew install "$package"
}
```

**Error Handling**

- Use `set -e` for scripts that should exit on error
- Check command existence: `if command -v foo &>/dev/null; then`
- Exit with code 1 on failure

### Configuration Files

**General**

- Follow `.editorconfig`: 2-space indentation, UTF-8, trim trailing whitespace
- Use consistent commenting style: `# Comment` for bash/zsh
- Keep files organized with clear section headers

**Zsh**

- Use zsh-specific features (arrays, `[[ ]]`, etc.)
- Plugin configuration in `~/.zshrc`
- Environment variables in `~/.zshenv`

**Git**

- Keep gitconfig organized by section
- Use `[includeIf]` for work-specific overrides

### YAML/TOML/JSON (VS Code, etc.)

- 2-space indentation
- Alphabetical ordering within sections when possible
- Comment complex configurations

## Common Tasks

### Adding a New Tool Configuration

1. Create a new directory: `mkdir -p toolname`
2. Add config files at the same path they have relative to `$HOME`, keeping the leading `.`
   (e.g. `toolname/.config/toolname/config.toml`)
3. Files that must not be linked go in `toolname/.stow-local-ignore` (this replaces stow's
   default ignore list, so also list `\.git`, `\.gitignore` and `^/README.*`)
4. Run `make check PACKAGES=toolname`, then `make stow PACKAGES=toolname`
5. Add the package to the table in `README.md`

### Testing Changes

```sh
# Preview what stow will do (no changes)
stow -nv toolname

# Actually stow
stow toolname

# Restow (delete and re-stow)
stow -R toolname

# Delete symlinks
stow -D toolname
```

### Checking for Stow Conflicts

```sh
make check                      # against $HOME
make check TARGET="$(mktemp -d)" # against an empty home, as CI does
```

## Notes for Agents

- This is a **dotfiles repository** - not an application
- No build steps beyond stow
- No tests in the traditional sense
- The primary "linting" is shellcheck
- Configuration files are personal but well-documented
- Ask before making significant changes to configuration files
