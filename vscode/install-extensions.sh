#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Visual Studio Code extensions"

while IFS= read -r extension; do
    [[ -z "${extension}" || "${extension}" == \#* ]] && continue
    echo "Installing: ${extension}"
    code --install-extension "${extension}"
done < "${SCRIPT_DIR}/extensions.txt"
