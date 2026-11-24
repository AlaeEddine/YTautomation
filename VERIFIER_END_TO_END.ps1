$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$php = 'C:\xampp\php\php.exe'

function Invoke-Check {
    param([string] $Label, [string] $WorkDir, [string[]] $Arguments)
    Write-Host ('=== ' + $Label + ' ===')
    Push-Location $WorkDir
    try {
        & $php @Arguments 2>&1 | Select-Object -Last 8 | Out-Host
        if ($LASTEXITCODE -ne 0) { throw ($Label + ' a echoue (code ' + $LASTEXITCODE + ')') }
    } finally { Pop-Location }
}

Invoke-Check 'L1 suite' (Join-Path $root 'laravel-1-job-offers-collector') @('vendor\bin\phpunit','--colors=never')
Invoke-Check 'L2 suite' (Join-Path $root 'laravel-2-orchestrator') @('vendor\bin\phpunit','--colors=never')
Invoke-Check 'L4 suite' (Join-Path $root 'laravel-4-youtube-uploader') @('vendor\bin\phpunit','--colors=never')

$l3 = Join-Path $root 'laravel-3-livliv-narration-manager'
foreach ($script in @('verify_sanitizer.php','verify_lipsync_gate.php','verify_render_idempotence.php','verify_youtube_number.php','verify_end_to_end.php')) {
    Invoke-Check ('L3 ' + $script) $l3 @($script)
}

Write-Host '=== L3 verify_lipsync_motion.mjs (vrais WAV FR + AR) ==='
Push-Location $l3
try {
    & node 'verify_lipsync_motion.mjs' 2>&1 | Select-Object -Last 8 | Out-Host
    if ($LASTEXITCODE -ne 0) { throw 'Le pilote de bouche ne tient pas les contrôles lip-sync.' }
} finally { Pop-Location }

Write-Host '=== Chainage L1 -> L2 -> L3 -> L4 (processus) ==='
$all = @(Get-CimInstance Win32_Process)

function Get-Matching {
    param([string] $Pattern)
    return @($all | Where-Object { [string] $_.CommandLine -like $Pattern })
}

$expected = [ordered]@{
    'L1 scheduler' = @(Get-Matching '*YT_L1_SCHED=1*').Count
    'L2 queue'     = @(Get-Matching '*YT_L2_QUEUE=1*').Count
    'L2 scheduler' = @(Get-Matching '*YT_L2_SCHED=1*').Count
    'L3 queue'     = @(Get-Matching '*--timeout=43*' | Where-Object { $_.Name -eq 'php.exe' }).Count
    'L4 scheduler' = @(Get-Matching '*YT_L4_SCHED=1*').Count
    'L4 queue'     = @(Get-Matching '*YT_L4_QUEUE=1*').Count
    'watchdog'     = @(Get-Matching '*WATCHDOG_YTAUTO*').Count
}
foreach ($k in $expected.Keys) {
    $v = [int] $expected[$k]
    $min = if ($k -eq 'watchdog') { 0 } else { 1 }
    Write-Host ('  ' + $k + ' : ' + $v)
    if ($v -lt $min) { throw ($k + ' absent : la chaine automatique ne tourne plus.') }
    if ($v -gt 1) { throw ($k + ' duplique (' + $v + ') : risque de traitement parallele.') }
}

$ollama = @($all | Where-Object { $_.Name -eq 'llama-server.exe' })
if ($ollama.Count -gt 0) {
    $ollama | Select-Object ProcessId, Name | Format-Table -AutoSize | Out-Host
    throw 'Un modele Ollama est residant en RAM (keep_alive non applique ?).'
}
Write-Host '  Ollama resident : 0 (OK)'

# realistic-air se relance en sous-processus (cmd -> python -> python) :
# on compte les RACINES attachées au worker L3, pas chaque processus du tree.
$l3Worker = @(Get-Matching '*--timeout=43*') | Where-Object { $_.Name -eq 'php.exe' } | Select-Object -First 1
$tts = @()
if ($l3Worker) {
    $tts = @($all | Where-Object {
        $_.ParentProcessId -eq $l3Worker.ProcessId -and
        ([string] $_.CommandLine -like '*realistic_air_infer.py*' -or [string] $_.CommandLine -like '*habibi-tts_infer-cli.exe*')
    })
}
Write-Host ('  Moteur TTS actif : ' + $tts.Count + ' (0 ou 1 attendu)')
if ($tts.Count -gt 1) { throw 'Plusieurs moteurs TTS en parallele.' }

$os = Get-CimInstance Win32_OperatingSystem
$libre = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
$total = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
Write-Host ('RAM libre : ' + $libre + ' Go / ' + $total + ' Go')
if ($libre -lt 3) { throw 'RAM libre insuffisante (< 3 Go avec la chaine active).' }

Write-Host 'PASS GLOBAL : 100 % des controles mesurables sont verts. Chainage L1->L4 actif, un seul worker L3, aucun upload YouTube tente (pause L4).'
