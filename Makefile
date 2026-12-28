SHELL := bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

# Directory that packages are stowed into (override for dry runs, e.g. TARGET=$(mktemp -d))
TARGET ?= $(HOME)
# Top-level directories that are not stow packages
NON_PACKAGES := docs scripts wsl
PACKAGES ?= $(filter-out $(NON_PACKAGES),$(patsubst %/,%,$(sort $(wildcard */))))
# Created up front so stow links individual files instead of folding the whole
# directory into the repo (which would put keys/credentials inside the repo)
PRIVATE_DIRS := .aws .gnupg .ssh

.PHONY: help packages lint check stow restow unstow

help: ## Show available targets
	@grep -E '^[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'
	@echo
	@echo "Variables: PACKAGES=\"git zsh\" (default: all), TARGET=dir (default: \$$HOME)"

packages: ## List stow packages
	@printf '%s\n' $(PACKAGES)

lint: ## Run ShellCheck on all bash/sh scripts
	@git ls-files -z -- '*.sh' 'bin/.local/bin/*' \
		| xargs -0 awk 'FNR == 1 { if ($$0 ~ /^#!.*[\/ ](ba|da|k)?sh([[:space:]]|$$)/) print FILENAME; nextfile }' \
		| xargs -r shellcheck --enable=quote-safe-variables
	@echo "ShellCheck passed"

check: ## Dry-run stow for all packages and report conflicts
	stow --no --target="$(TARGET)" $(PACKAGES)
	@echo "No stow conflicts in $(TARGET)"

_private-dirs:
	@for dir in $(PRIVATE_DIRS); do \
		[[ -e "$(TARGET)/$$dir" || -L "$(TARGET)/$$dir" ]] || install -d -m 700 "$(TARGET)/$$dir"; \
	done

stow: _private-dirs ## Symlink packages into TARGET
	stow --verbose --target="$(TARGET)" $(PACKAGES)

restow: _private-dirs ## Re-symlink packages (prunes stale links)
	stow --verbose --restow --target="$(TARGET)" $(PACKAGES)

unstow: ## Remove package symlinks from TARGET
	stow --verbose --delete --target="$(TARGET)" $(PACKAGES)
