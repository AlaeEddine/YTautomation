$ErrorActionPreference = 'SilentlyContinue'

# YTautomation watchdog - ASCII only (PowerShell 5.1 reads this as ANSI).
# Checks every minute that L1 -> L2 -> L3 -> L4 workers are alive.
# If one died, it calls demarrer-tout.bat queues, which is idempotent.
# It also enforces exactly ONE L3 queue worker (video by video).

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$logDir = Join-Path $root 'laravel-3-livliv-narration-manager\storage\logs'
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
$logFile = Join-Path $logDir 'watchdog.log'

function Write-Log {
    param([string] $Message)
    $line = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ' + $Message
    Add-Content -LiteralPath $logFile -Value $line
}

# --- Singleton : un seul surveillant doit tourner. Sans ce garde-fou, deux
# copies rappellent chacune `demarrer-tout.bat queues` et creent des doublons.
$selfPidFile = Join-Path $root 'laravel-3-livliv-narration-manager\storage\app\worker-YT_WATCHDOG.pid'
$watchdogs = @(Get-CimInstance Win32_Process | Where-Object {
    $_.Name -eq 'powershell.exe' -and
    $_.CommandLine -like '*-File*WATCHDOG_YTAUTO*' -and
    $_.CommandLine -notlike '*-Command*'
})
if ($watchdogs.Count -gt 1) {
    $oldest = $watchdogs | Sort-Object CreationDate | Select-Object -First 1
    if ($oldest.ProcessId -ne $PID) { exit }
}
Set-Content -LiteralPath $selfPidFile -Value $PID -Encoding ascii

$workers = @(
    @{ Name = 'YT_L1_SCHED'; Pattern = 'artisan schedule:work'; Dir = 'laravel-1-job-offers-collector' },
    @{ Name = 'YT_L2_QUEUE'; Pattern = 'artisan queue:work --queue=default'; Dir = 'laravel-2-orchestrator' },
    @{ Name = 'YT_L2_SCHED'; Pattern = 'artisan schedule:work'; Dir = 'laravel-2-orchestrator' },
    @{ Name = 'YT_L3_QUEUE'; Pattern = 'artisan queue:work'; Dir = 'laravel-3-livliv-narration-manager' },
    @{ Name = 'YT_L4_SCHED'; Pattern = 'artisan schedule:work'; Dir = 'laravel-4-youtube-uploader' },
    @{ Name = 'YT_L4_QUEUE'; Pattern = 'l4-database'; Dir = 'laravel-4-youtube-uploader' },
    @{ Name = 'YT_L6_SCHED'; Pattern = 'artisan schedule:work'; Dir = 'laravel-6-analytics-intelligence' },
    @{ Name = 'YT_L6_QUEUE_DEFAULT'; Pattern = 'l6-database --queue=l6-default'; Dir = 'laravel-6-analytics-intelligence' },
    @{ Name = 'YT_L6_QUEUE_CPU'; Pattern = 'l6-database --queue=l6-cpu'; Dir = 'laravel-6-analytics-intelligence' }
)

while ($true) {
    $dead = @()

    foreach ($w in $workers) {
        $pidFile = Join-Path $root ($w.Dir + '\storage\app\worker-' + $w.Name + '.pid')
        $alive = $false

        if (Test-Path $pidFile) {
            $pidText = (Get-Content -LiteralPath $pidFile -Raw).Trim()
            if ($pidText -match '^\d+$') {
                $proc = Get-CimInstance Win32_Process -Filter ('ProcessId = ' + $pidText)
                if ($proc -and $proc.CommandLine -like ('*' + $w.Pattern + '*')) { $alive = $true }
            }
        }

        if (-not $alive) {
            # A wrapper cmd.exe may still carry the marker even if the PID file
            # was written for a child that has since exited.
            $marked = Get-CimInstance Win32_Process | Where-Object {
                $_.CommandLine -like ('*' + $w.Name + '=1*') -and
                $_.CommandLine -like ('*' + $w.Pattern + '*')
            }
            if ($marked) { $alive = $true }
        }

        # Un worker L2 demarre a la main (sans le marqueur cmd) est quand
        # meme un vrai worker : sans ce filet, le watchdog en lance un
        # second et les deux se partagent la file -> double generation.
        # Le --timeout=43 identifie L3, jamais L2.
        if (-not $alive -and $w.Name -eq 'YT_L2_QUEUE') {
            $plainL2 = Get-CimInstance Win32_Process | Where-Object {
                ($_.Name -eq 'php.exe' -or $_.Name -eq 'cmd.exe') -and
                $_.CommandLine -like '*artisan queue:work --queue=default*' -and
                $_.CommandLine -notlike '*--timeout=43*'
            }
            if ($plainL2) { $alive = $true }
        }

        if (-not $alive) { $dead += $w.Name }
    }

    if ($dead.Count -gt 0) {
        Write-Log ('WORKERS MORTS : ' + ($dead -join ', ') + ' -> relance')
        & cmd.exe /c ('"' + (Join-Path $root 'demarrer-tout.bat') + '" queues') | Out-Null
    }

    # Enforce one and only one L3 worker. The timeout flag is specific to L3
    # (L2 has no timeout, L4 uses l4-database).
    $l3 = @(Get-CimInstance Win32_Process | Where-Object {
        $_.Name -eq 'php.exe' -and
        $_.CommandLine -like '*artisan queue:work*' -and
        $_.CommandLine -like '*--timeout=43*'
    })

    if ($l3.Count -gt 1) {
        $keep = $l3[0]
        foreach ($extra in $l3[1..($l3.Count - 1)]) {
            Write-Log ('DOUBLON L3 ARRETE : PID ' + $extra.ProcessId)
            Stop-Process -Id $extra.ProcessId -Force -ErrorAction SilentlyContinue
        }
        $pidFile = Join-Path $root 'laravel-3-livliv-narration-manager\storage\app\worker-YT_L3_QUEUE.pid'
        Set-Content -LiteralPath $pidFile -Value $keep.ProcessId -Encoding ascii
    }

    Start-Sleep -Seconds 60
}
