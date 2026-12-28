#!/usr/bin/env bash
# Back up Windows Terminal settings into this directory (run from WSL).
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

windows_user="$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')"
if [[ -z "${windows_user}" ]]; then
    echo "Could not determine the Windows user (is this WSL?)"
    exit 1
fi
windows_user_profile="/mnt/c/Users/${windows_user}"
terminal_settings="${windows_user_profile}/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json"

#cp "${SCRIPT_DIR}/.wslconfig" "${windows_user_profile}/.wslconfig"

# Windows Terminal settings
# cp "${SCRIPT_DIR}/terminal-settings.json" "${terminal_settings}"
cp "${terminal_settings}" "${SCRIPT_DIR}/terminal-settings.json"
