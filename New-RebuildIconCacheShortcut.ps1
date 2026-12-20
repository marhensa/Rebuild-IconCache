param(
    [switch]$NoOpen
)
# Creates "Rebuild Icon Cache.lnk" on the Desktop, pointing at this repo's
# script and icon (paths resolved from this script's own location, so it
# works wherever the repo was cloned). Then opens Explorer with the new
# shortcut selected, ready to right-click > Pin to taskbar.
$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot
if (-not $dir) { $dir = Split-Path -Parent $MyInvocation.MyCommand.Path }
$script = Join-Path $dir 'Rebuild-IconCache.ps1'
$ico = Join-Path $dir 'Rebuild-IconCache.ico'
if (-not (Test-Path -LiteralPath $script)) { throw "Not found: $script" }

$desktop = [Environment]::GetFolderPath('Desktop')
$lnkPath = Join-Path $desktop 'Rebuild Icon Cache.lnk'
$ws = New-Object -ComObject WScript.Shell
$s = $ws.CreateShortcut($lnkPath)
$s.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$s.Arguments = '-WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -File "' + $script + '"'
$s.WorkingDirectory = $dir
if (Test-Path -LiteralPath $ico) { $s.IconLocation = $ico + ',0' }
$s.Description = 'Rebuild Windows icon cache - fixes blank/missing taskbar icons'
$s.WindowStyle = 7
$s.Save()

Write-Host "Created: $lnkPath"
Write-Host "Next: right-click it > Pin to taskbar (Windows 11 blocks silent pinning)."
if (-not $NoOpen) {
    Start-Process explorer.exe -ArgumentList ('/select,"' + $lnkPath + '"')
}