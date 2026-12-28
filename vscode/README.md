# VScode

In Windows the settings.json are stored at `%APPDATA%\Code\User\settings.json`

## Terminal icons (eza, starship, etc.)

The integrated terminal uses `MesloLGS NF`, set in
[vscode-server/.vscode-server/data/Machine/settings.json](../vscode-server/.vscode-server/data/Machine/settings.json).
VS Code renders fonts on the **client** machine, so when connected to WSL (or SSH)
the font must be installed on **Windows**, not inside Linux. If it is missing,
icons show up as boxes or blanks.

Install it for the current Windows user (no admin needed). Run from PowerShell,
or from WSL via `powershell.exe -NoProfile -Command '...'`:

```pwsh
$dir  = "$env:LOCALAPPDATA\Microsoft\Windows\Fonts"
$reg  = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts"
$base = "https://github.com/romkatv/powerlevel10k-media/raw/master"
New-Item -ItemType Directory -Force $dir | Out-Null
foreach ($s in "Regular", "Bold", "Italic", "Bold Italic") {
  $f = "MesloLGS NF $s.ttf"; $p = Join-Path $dir $f
  Invoke-WebRequest -UseBasicParsing -Uri ("$base/" + [uri]::EscapeDataString($f)) -OutFile $p
  New-ItemProperty -Path $reg -Name "MesloLGS NF $s (TrueType)" -Value $p -PropertyType String -Force | Out-Null
}
```

Then fully close **all** VS Code windows (Reload Window is not enough) and
reopen. Verify with `ll` or `eza --icons=always`.

Check whether the font is installed from WSL:

```sh
ls /mnt/c/Windows/Fonts /mnt/c/Users/$USER/AppData/Local/Microsoft/Windows/Fonts | grep -i meslo
```

### Windows Terminal

Windows Terminal also needs the font selected. In
`%LOCALAPPDATA%\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json`
set it for all profiles (or via Settings > Defaults > Appearance > Font face):

```json
"profiles": {
  "defaults": {
    "font": { "face": "MesloLGS NF" }
  }
}
```

Make sure no profile in `profiles.list` overrides `font.face`. Restart Windows
Terminal after installing the font.

## Prompt templates

The prompt files are stored at `C:\Users\<USER>\AppData\Roaming\Code\User\prompts`
