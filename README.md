# Rebuild Icon Cache

Fixes random blank/missing Windows 11 taskbar icons — the ones that appear
after switching between virtual desktops and stick around until Explorer is
restarted. Same fix as WinToys: Health > Icons cache > Rebuild.

> **TL;DR:** Clone → double-click `Install.bat` → right-click the Desktop shortcut → Pin to taskbar. Whenever taskbar icons go blank, click it.

## What it does

Default (full rebuild):

1. Stops `explorer.exe` (taskbar/desktop disappear for a few seconds)
2. Deletes `iconcache*.db` in `%LOCALAPPDATA%\Microsoft\Windows\Explorer`
   plus the legacy `%LOCALAPPDATA%\IconCache.db`
3. Restarts Explorer (guaranteed, even if deletion fails)
4. Runs `ie4uinit.exe -show`

Notes:

- Open File Explorer windows will close — save work first.
- No administrator rights needed.
- Thumbnail cache (`thumbcache*.db`) is deliberately left alone.

## Usage

Double-click `Install.bat` in the cloned folder (no terminal needed), or run the installer from PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\New-RebuildIconCacheShortcut.ps1
```

It creates `Rebuild Icon Cache.lnk` on your Desktop pointing at this
clone's script and icon, then opens Explorer with it selected. Pin it:
right-click the shortcut > **Pin to taskbar**. (Windows 11 blocks
silent/programmatic pinning, and dragging to the taskbar no longer pins,
so this one-time right-click is required. If "Pin to taskbar" is missing,
use **Pin to Start**, then right-click its Start tile > **Pin to taskbar**.)

Clicking the pinned icon runs the full rebuild silently (no console window).

Manual equivalent — create a shortcut with these properties:

- Target: `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`
- Arguments: `-WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File "<path-to-folder>\Rebuild-IconCache.ps1"`
- Start in: the folder containing the script
- Icon: `Rebuild-IconCache.ico`, index 0

## Options

Run directly from PowerShell instead of via the shortcut:

```powershell
# Soft refresh only: ie4uinit -show, Explorer is not restarted
.\Rebuild-IconCache.ps1 -Soft

# Dry run: log what would be deleted, change nothing
.\Rebuild-IconCache.ps1 -DryRun
```

## Files

- `Rebuild-IconCache.ps1` — the rebuild script
- `Install.bat` — double-clickable wrapper around the installer
- `New-RebuildIconCacheShortcut.ps1` — creates the Desktop Rebuild Icon Cache shortcut for this clone location
- `Rebuild-IconCache.ico` — multi-resolution shortcut icon (16-256px)
- `rebuild.log` — created next to the script on every run (gitignored)

## Requirements

Windows 10/11 with built-in Windows PowerShell 5.1 or newer.