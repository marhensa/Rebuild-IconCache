param(
    [switch]$Soft,
    [switch]$DryRun
)
# Rebuild Windows icon cache - equivalent of WinToys Health > Icons cache > Rebuild
# Full (default): stop explorer, delete iconcache*.db + legacy IconCache.db, restart explorer.
# Soft (-Soft): ie4uinit -show only, no explorer restart, no windows closed.
# DryRun (-DryRun): log what would be deleted, change nothing.
# Deliberately does NOT delete thumbcache*.db - that only forces slow thumbnail rebuilds.
$ErrorActionPreference = 'SilentlyContinue'
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$logFile = Join-Path $scriptDir 'rebuild.log'

function Write-Log([string]$msg) {
    $line = '{0} {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $msg
    Add-Content -Path $logFile -Value $line
}

$mutex = New-Object System.Threading.Mutex($false, 'RebuildIconCache')
if (-not $mutex.WaitOne(0)) {
    Write-Log 'Already running, exiting.'
    return
}

try {
    $explorerDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Explorer'
    $legacyCache = Join-Path $env:LOCALAPPDATA 'IconCache.db'
    $targets = @()
    $targets += Get-ChildItem -Path $explorerDir -Filter 'iconcache*.db' -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $legacyCache) {
        $targets += Get-Item -LiteralPath $legacyCache -Force
    }

    if ($DryRun) {
        Write-Log ('DryRun: would stop explorer, delete {0} cache file(s), restart explorer, run ie4uinit -show.' -f $targets.Count)
        $targets | ForEach-Object { Write-Log ('  would delete: ' + $_.FullName) }
        return
    }

    if ($Soft) {
        & "$env:SystemRoot\System32\ie4uinit.exe" -show
        Write-Log 'Soft refresh done (ie4uinit -show). Explorer not restarted.'
        return
    }

    Write-Log ('Full rebuild: stopping explorer, deleting {0} cache file(s). File Explorer windows will close.' -f $targets.Count)
    try {
        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        for ($i = 0; $i -lt 20; $i++) {
            if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { break }
            Start-Sleep -Milliseconds 250
        }
        Start-Sleep -Milliseconds 500

        $deleted = 0
        foreach ($f in $targets) {
            for ($attempt = 0; $attempt -lt 3; $attempt++) {
                try {
                    Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop
                    $deleted++
                    break
                } catch {
                    Start-Sleep -Milliseconds 400
                }
            }
        }
        Write-Log ('Deleted {0} of {1} cache files.' -f $deleted, $targets.Count)
        & "$env:SystemRoot\System32\ie4uinit.exe" -show
    } finally {
        if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) {
            Start-Process "$env:SystemRoot\explorer.exe"
        }
    }
    Start-Sleep -Seconds 1
    & "$env:SystemRoot\System32\ie4uinit.exe" -show
    Write-Log 'Full rebuild done. Explorer restarted; icon cache regenerates as icons are shown.'
} catch {
    Write-Log ('ERROR: ' + $_.Exception.Message)
    if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) {
        Start-Process "$env:SystemRoot\explorer.exe"
    }
} finally {
    $mutex.ReleaseMutex()
    $mutex.Dispose()
}