#!/usr/bin/env bash
# Sync VS Code user settings between Windows and this repo (run from WSL).
#   -b, --backup  copy Windows settings into the repo (default)
#   -a, --apply   copy the repo settings to Windows
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_SETTINGS="${SCRIPT_DIR}/.vscode-server/data/Machine/settings.json"

apply=false
backup=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        -a|--apply)
            apply=true
            shift
            ;;
        -b|--backup)
            backup=true
            shift
            ;;
        *)
            echo "Unknown argument: $1"
            exit 1
            ;;
    esac
done

# Default to backing up settings if no option is provided
if [[ "${backup}" == false && "${apply}" == false ]]; then
    backup=true
fi

windows_user="$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')"
if [[ -z "${windows_user}" ]]; then
    echo "Could not determine the Windows user (is this WSL?)"
    exit 1
fi
windows_settings="/mnt/c/Users/${windows_user}/AppData/Roaming/Code/User/settings.json"

if [[ "${backup}" == true ]]; then
    echo "backup existing settings"
    mkdir -p "$(dirname "${REPO_SETTINGS}")"
    cp "${windows_settings}" "${REPO_SETTINGS}"
else
    echo "apply new settings"
    cp "${REPO_SETTINGS}" "${windows_settings}"
fi

echo "sync complete"
