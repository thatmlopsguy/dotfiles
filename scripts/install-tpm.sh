#!/usr/bin/env bash
set -e

TPM_DIR="${HOME}/.tmux/plugins/tpm"

if [[ -d "${TPM_DIR}" ]]; then
    echo "[*] tpm already installed at ${TPM_DIR}"
    exit 0
fi

echo "[*] Install tpm"
git clone --depth=1 https://github.com/tmux-plugins/tpm "${TPM_DIR}"
