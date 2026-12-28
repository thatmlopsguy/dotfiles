#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Exporting Visual Studio Code extensions"

# Keep only publisher.extension ids (drops headers such as "Extensions installed on WSL: ...")
code --list-extensions | grep -E '^[^[:space:]]+\.[^[:space:]]+$' > "${SCRIPT_DIR}/extensions.txt"
