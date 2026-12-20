@echo off
rem Double-click installer: creates the Desktop shortcut (see New-RebuildIconCacheShortcut.ps1)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0New-RebuildIconCacheShortcut.ps1" %*
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Installer failed with exit code %ERRORLEVEL%.
    pause
)