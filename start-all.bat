@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title YTautomation - demarrage automatique L1 L2 L3 L4

rem ============================================================================
rem YTautomation - lanceur Windows des 4 applications Laravel
rem A placer a la racine du depot, a cote des dossiers laravel-1..laravel-4.
rem
rem Usage :
rem   demarrer-tout.bat          Demarre toute la chaine automatique
rem   demarrer-tout.bat status  Affiche les processus demarres par ce BAT
rem   demarrer-tout.bat stop    Arrete uniquement ces processus et leurs enfants
rem   demarrer-tout.bat logs    Ouvre les journaux
rem
rem Ce BAT ne lance AUCUNE migration et ne supprime aucune donnee.
rem Il active volontairement l'automatisme L2 via pipeline:toggle --resume.
rem Il lance l4:select une fois au demarrage, sans --force (idempotent).
rem ============================================================================

set "ROOT=%~dp0"
set "L1=%ROOT%laravel-1-job-offers-collector"
set "L2=%ROOT%laravel-2-orchestrator"
set "L3=%ROOT%laravel-3-livliv-narration-manager"
set "L4=%ROOT%laravel-4-youtube-uploader"
set "PLAYER=%ROOT%livliv-dev\player"
set "VOICES=%ROOT%voices"
set "RUNTIME=%ROOT%runtime"
set "PIDDIR=%RUNTIME%\pids"
set "LOGDIR=%RUNTIME%\logs"
set "PHP=C:\xampp\php\php.exe"
set "OLLAMA_EXE=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"
set "REALISTICAIR_PY=C:\AI-TTS\realistic-air\realistic-air-env\Scripts\python.exe"
set "REALISTICAIR_MODEL=C:\AI-TTS\realistic-air\realistic-air-model"
set "HABIBI_CLI=C:\AI-TTS\habibi-env\Scripts\habibi-tts_infer-cli.exe"

if /I "%~1"=="stop" goto :stop
if /I "%~1"=="status" goto :status
if /I "%~1"=="logs" goto :logs
if not "%~1"=="" goto :usage

rem ---------------------------------------------------------------------------
rem 0. Verifications statiques : chemins, versions et dependances indispensables
rem ---------------------------------------------------------------------------
if not exist "%PHP%" (
    set "PHP="
    for /f "delims=" %%P in ('where php 2^>nul') do if not defined PHP set "PHP=%%P"
)
if not defined PHP (
    echo [ERREUR] PHP introuvable. XAMPP attendu dans C:\xampp ou PHP dans PATH.
    goto :fatal
)

if not exist "%L1%\artisan" goto :missing_projects
if not exist "%L2%\artisan" goto :missing_projects
if not exist "%L3%\artisan" goto :missing_projects
if not exist "%L4%\artisan" goto :missing_projects

set "MISSING=0"
for %%D in ("%L1%" "%L2%" "%L3%" "%L4%") do (
    if not exist "%%~D\.env" (
        echo [MANQUANT] %%~D\.env
        set "MISSING=1"
    )
    if not exist "%%~D\vendor\autoload.php" (
        echo [MANQUANT] %%~D\vendor\autoload.php
        set "MISSING=1"
    )
)

rem L1 : le scheduler appelle crawler:run --due, qui lance Node + Playwright.
if not exist "%L1%\crawler\index.js" (
    echo [MANQUANT] L1 crawler\index.js
    set "MISSING=1"
)
if not exist "%L1%\crawler\node_modules\playwright\package.json" (
    echo [MANQUANT] L1 crawler\node_modules\playwright
    set "MISSING=1"
)

rem L3 : le worker execute le TTS, le rendu Puppeteer/Chromium et FFmpeg.
if not exist "%L3%\video-renderer\render.mjs" (
    echo [MANQUANT] L3 video-renderer\render.mjs
    set "MISSING=1"
)
if not exist "%L3%\video-renderer\node_modules\puppeteer\package.json" (
    echo [MANQUANT] L3 video-renderer\node_modules\puppeteer
    set "MISSING=1"
)
if not exist "%L3%\video-renderer\node_modules\ffmpeg-static\ffmpeg.exe" (
    echo [MANQUANT] L3 ffmpeg-static\ffmpeg.exe
    set "MISSING=1"
)
if not exist "%PLAYER%\dist\index.js" (
    echo [MANQUANT] Livliv player\dist\index.js : %PLAYER%
    set "MISSING=1"
)
if not exist "%PLAYER%\dist\voice.js" (
    echo [MANQUANT] Livliv player\dist\voice.js : %PLAYER%
    set "MISSING=1"
)

rem TTS configurés dans le .env L3 : ces composants sont requis pour FR et AR.
if not exist "%REALISTICAIR_PY%" (
    echo [MANQUANT] Realistic-Air Python : %REALISTICAIR_PY%
    set "MISSING=1"
)
if not exist "%L3%\scripts\tts\realistic_air_infer.py" (
    echo [MANQUANT] Script Realistic-Air : %L3%\scripts\tts\realistic_air_infer.py
    set "MISSING=1"
)
if not exist "%REALISTICAIR_MODEL%" (
    echo [MANQUANT] Modele Realistic-Air : %REALISTICAIR_MODEL%
    set "MISSING=1"
)
if not exist "%HABIBI_CLI%" (
    echo [MANQUANT] Habibi CLI : %HABIBI_CLI%
    set "MISSING=1"
)
for %%F in (francais1.mp3 francais1.txt arab1.mp3 arab1.txt) do (
    if not exist "%VOICES%\%%F" (
        echo [MANQUANT] Voix L3 : %VOICES%\%%F
        set "MISSING=1"
    )
)

if "%MISSING%"=="1" goto :dependencies_missing

"%PHP%" -r "exit(version_compare(PHP_VERSION, '8.3.0', '>=') ? 0 : 1);" >nul 2>&1
if errorlevel 1 (
    echo [ERREUR] PHP 8.3 minimum requis par L1. Version detectee :
    "%PHP%" -v
    goto :fatal
)
where node >nul 2>&1
if errorlevel 1 (
    echo [ERREUR] Node.js introuvable dans PATH. L1 et le rendu L3 en ont besoin.
    goto :fatal
)

if not exist "%PIDDIR%" mkdir "%PIDDIR%" >nul 2>&1
if not exist "%LOGDIR%" mkdir "%LOGDIR%" >nul 2>&1
set "YTA_PHP=%PHP%"

echo.
echo ============================================================================
echo  YTautomation - demarrage automatique L1 / L2 / L3 / L4
echo  Racine : %ROOT%
echo  PHP    : %PHP%
echo ============================================================================

rem ---------------------------------------------------------------------------
rem 1. Services locaux : Apache est necessaire pour L2 -> API L3; MySQL pour tous.
rem ---------------------------------------------------------------------------
echo.
echo [1/5] Apache / MySQL / Ollama

netstat -ano | findstr /R /C:":80 .*LISTENING" >nul
if errorlevel 1 (
    if exist "C:\xampp\apache_start.bat" (
        echo [START] Apache XAMPP
        start "" /min /D "C:\xampp" cmd.exe /d /c apache_start.bat
    ) else (
        echo [ERREUR] Aucun service sur le port 80 et C:\xampp\apache_start.bat absent.
        goto :fatal
    )
) else (
    echo [OK] Port 80 deja en ecoute.
)

set /a APACHE_TRIES=0
:wait_apache
netstat -ano | findstr /R /C:":80 .*LISTENING" >nul
if not errorlevel 1 goto :apache_ready
set /a APACHE_TRIES+=1
if %APACHE_TRIES% GEQ 25 (
    echo [ERREUR] Apache ne repond pas sur le port 80 apres 25 secondes.
    goto :fatal
)
timeout /t 1 /nobreak >nul
goto :wait_apache
:apache_ready
echo [OK] Port 80 disponible.

netstat -ano | findstr /R /C:":3306 .*LISTENING" >nul
if errorlevel 1 (
    if exist "C:\xampp\mysql_start.bat" (
        echo [START] MySQL XAMPP
        start "" /min /D "C:\xampp" cmd.exe /d /c mysql_start.bat
    ) else (
        echo [ERREUR] Aucun service sur le port 3306 et C:\xampp\mysql_start.bat absent.
        goto :fatal
    )
) else (
    echo [OK] MySQL deja en ecoute sur 3306.
)

set /a MYSQL_TRIES=0
:wait_mysql
netstat -ano | findstr /R /C:":3306 .*LISTENING" >nul
if not errorlevel 1 goto :mysql_ready
set /a MYSQL_TRIES+=1
if %MYSQL_TRIES% GEQ 30 (
    echo [ERREUR] MySQL ne repond pas sur le port 3306 apres 30 secondes.
    goto :fatal
)
timeout /t 1 /nobreak >nul
goto :wait_mysql
:mysql_ready
echo [OK] MySQL disponible.

netstat -ano | findstr /R /C:":11434 .*LISTENING" >nul
if not errorlevel 1 (
    echo [OK] Ollama deja actif sur 11434.
) else if exist "%OLLAMA_EXE%" (
    echo [START] Ollama serve
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:OLLAMA_EXE -ArgumentList 'serve' -WindowStyle Hidden" >nul 2>&1
) else (
    echo [INFO] Ollama non trouve a l'emplacement standard; demarrage ignore.
)

rem ---------------------------------------------------------------------------
rem 2. Nettoyage du cache de configuration : necessaire pour l'override L4.
rem Aucune donnee/metadonee n'est supprimee; seul le cache config Laravel est retire.
rem ---------------------------------------------------------------------------
echo.
echo [2/5] Rechargement des configurations Laravel
for %%D in ("%L1%" "%L2%" "%L3%" "%L4%") do (
    pushd "%%~D"
    "%PHP%" artisan config:clear >nul 2>&1
    if errorlevel 1 (
        echo [ERREUR] artisan config:clear a echoue dans %%~D
        popd
        goto :fatal
    )
    popd
)
echo [OK] Cache de configuration vide pour les quatre applications.

rem ---------------------------------------------------------------------------
rem 3. Activer L2 en base et rattraper la selection L4 d'aujourd'hui.
rem pipeline:toggle --resume est idempotent. l4:select n'utilise pas --force.
rem ---------------------------------------------------------------------------
echo.
echo [3/5] Activation L2, selection L4 et diagnostics applicatifs
pushd "%L2%"
"%PHP%" artisan pipeline:toggle --resume > "%LOGDIR%\L2_AUTO_RESUME.log" 2>&1
set "L2_RESUME_CODE=%ERRORLEVEL%"
popd
if not "%L2_RESUME_CODE%"=="0" (
    echo [ERREUR] Impossible d'activer l'automatisme L2. Voir %LOGDIR%\L2_AUTO_RESUME.log
    goto :fatal
)
echo [OK] L2 automatic processing active (voir L2_AUTO_RESUME.log).

pushd "%L4%"
"%PHP%" artisan l4:select > "%LOGDIR%\L4_BOOT_SELECT.log" 2>&1
set "L4_SELECT_CODE=%ERRORLEVEL%"
popd
if not "%L4_SELECT_CODE%"=="0" (
    echo [ATTENTION] l4:select au demarrage a echoue. Voir %LOGDIR%\L4_BOOT_SELECT.log
    echo             Le scheduler L4 retentera selon sa planification.
) else (
    echo [OK] Verification/selection quotidienne L4 executee (sans --force).
)

rem Diagnostics applicatifs en lecture seule : ils ecrivent leurs resultats dans logs.
pushd "%L3%"
"%PHP%" artisan narration:check > "%LOGDIR%\L3_BOOT_CHECK.log" 2>&1
set "L3_CHECK_CODE=%ERRORLEVEL%"
popd
findstr /L /C:"[FAIL]" /C:"[HINT]" "%LOGDIR%\L3_BOOT_CHECK.log" >nul
if not errorlevel 1 echo [ATTENTION] Le diagnostic L3 contient des FAIL/HINT. Voir L3_BOOT_CHECK.log.
if not "%L3_CHECK_CODE%"=="0" echo [ATTENTION] narration:check a retourne %L3_CHECK_CODE%. Voir L3_BOOT_CHECK.log.

pushd "%L4%"
"%PHP%" artisan l4:doctor > "%LOGDIR%\L4_BOOT_CHECK.log" 2>&1
set "L4_CHECK_CODE=%ERRORLEVEL%"
popd
findstr /I /C:"ERREUR" /C:"ATTENTION" "%LOGDIR%\L4_BOOT_CHECK.log" >nul
if not errorlevel 1 echo [ATTENTION] Le diagnostic L4 contient des erreurs/avertissements. Voir L4_BOOT_CHECK.log.
if not "%L4_CHECK_CODE%"=="0" echo [ATTENTION] l4:doctor a retourne %L4_CHECK_CODE%. Voir L4_BOOT_CHECK.log.

rem Test de la liaison L2 -> API L3 (probe uniquement, aucun job de narration cree).
pushd "%L2%"
"%PHP%" artisan pipeline:inspect-narration > "%LOGDIR%\L2_L3_API_CHECK.log" 2>&1
set "L2_L3_CHECK_CODE=%ERRORLEVEL%"
popd
if not "%L2_L3_CHECK_CODE%"=="0" echo [ATTENTION] La liaison API L2 -> L3 echoue. Voir L2_L3_API_CHECK.log.

rem ---------------------------------------------------------------------------
rem 4. Demarrage des processus de fond selon le code des 4 applications.
rem ---------------------------------------------------------------------------
echo.
echo [4/5] Schedulers et workers Laravel

rem L1 : aucun queue worker. Ses deux taches sont dans routes/console.php.
call :start_worker "L1_SCHED" "%L1%" "schedule:work"
if errorlevel 1 goto :worker_error

rem L4 : queue dediee l4-database / table l4_jobs + scheduler L4.
rem Le retry_after est fixe a 3900s, au-dessus du timeout job de 3600s.
call :start_worker "L4_QUEUE" "%L4%" "queue:work l4-database --sleep=3 --timeout=3600 --tries=5"
if errorlevel 1 goto :worker_error
call :start_worker "L4_SCHED" "%L4%" "schedule:work"
if errorlevel 1 goto :worker_error

rem L3 : pas de scheduler. L2 l'appelle par API; worker unique pour TTS/video locaux.
call :start_worker "L3_QUEUE" "%L3%" "queue:work --queue=default --sleep=3 --timeout=43200 --tries=1"
if errorlevel 1 goto :worker_error

rem L2 : scheduler chaque minute + worker database/default (table l2_jobs).
call :start_worker "L2_QUEUE" "%L2%" "queue:work --queue=default --sleep=3 --timeout=660 --tries=1"
if errorlevel 1 goto :worker_error
call :start_worker "L2_SCHED" "%L2%" "schedule:work"
if errorlevel 1 goto :worker_error

rem ---------------------------------------------------------------------------
rem 5. Controle HTTP des vhosts : les noms .local doivent resoudre vers 127.0.0.1.
rem ---------------------------------------------------------------------------
echo.
echo [5/5] Controle HTTP des quatre applications
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "$targets=@('http://l1.ytauto.local','http://l2.ytauto.local','http://l3.ytauto.local','http://l4.ytauto.local'); foreach($u in $targets){ try { $r=Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 5; if([int]$r.StatusCode -lt 500){ Write-Host ('[HTTP OK] ' + $u + ' (' + $r.StatusCode + ')') } else { Write-Host ('[HTTP ERREUR] ' + $u + ' (' + $r.StatusCode + ')') } } catch { Write-Host ('[HTTP A VERIFIER] ' + $u + ' : ' + $_.Exception.Message) } }"

echo.
echo ============================================================================
echo  AUTOMATISATION DEMARREE
echo ============================================================================
echo  L1 : scheduler -> crawler:run --due (15 min) + auto-moderate (30 min)
echo  L2 : auto_enabled=ON + scheduler (1 min) + queue l2_jobs
echo  L3 : queue l3_jobs uniquement; API entrante depuis L2
echo  L4 : selection + scheduler + queue l4_jobs
echo.
echo  Logs : %LOGDIR%
echo  Etat : demarrer-tout.bat status
echo  Stop : demarrer-tout.bat stop
echo ============================================================================
start "" "http://l2.ytauto.local"
exit /b 0

rem ============================================================================
rem Sous-routines
rem ============================================================================
:start_worker
set "YTA_ROLE=%~1"
set "YTA_PROJECT=%~2"
set "YTA_ARTISAN=%~2\artisan"
set "YTA_COMMAND=%~3"
set "YTA_PIDFILE=%PIDDIR%\%~1.pid"
set "YTA_STDOUT=%LOGDIR%\%~1.out.log"
set "YTA_STDERR=%LOGDIR%\%~1.err.log"
set "YTA_PHP=%PHP%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; $pidFile=$env:YTA_PIDFILE; $expected=[char]34 + $env:YTA_ARTISAN + [char]34 + ' ' + $env:YTA_COMMAND; $oldId=0; if(Test-Path -LiteralPath $pidFile){try{$oldId=[int](Get-Content -LiteralPath $pidFile -Raw).Trim()}catch{$oldId=0}; if($oldId -gt 0){$old=Get-CimInstance Win32_Process -Filter ('ProcessId=' + $oldId) -ErrorAction SilentlyContinue; if($old -and $old.Name -ieq 'php.exe' -and $old.CommandLine -like ('*' + $expected + '*')){Write-Host ('[OK] Deja actif: ' + $env:YTA_ROLE + ' (PID ' + $oldId + ')'); exit 0}}; Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue}; Remove-Item -LiteralPath $env:YTA_STDOUT,$env:YTA_STDERR -Force -ErrorAction SilentlyContinue; if($env:YTA_ROLE -like 'L4_*'){$env:L4_QUEUE_RETRY_AFTER='3900'}; $p=Start-Process -FilePath $env:YTA_PHP -ArgumentList $expected -WorkingDirectory $env:YTA_PROJECT -WindowStyle Hidden -RedirectStandardOutput $env:YTA_STDOUT -RedirectStandardError $env:YTA_STDERR -PassThru; Set-Content -LiteralPath $pidFile -Value $p.Id -Encoding ascii; Start-Sleep -Milliseconds 1200; $check=Get-CimInstance Win32_Process -Filter ('ProcessId=' + $p.Id) -ErrorAction SilentlyContinue; if(-not $check){Remove-Item -LiteralPath $pidFile -Force -ErrorAction SilentlyContinue; Write-Error ('Processus termine au demarrage; voir ' + $env:YTA_STDERR); exit 2}; Write-Host ('[START] ' + $env:YTA_ROLE + ' (PID ' + $p.Id + ')')"
if errorlevel 1 (
    echo [ERREUR] Impossible de demarrer %~1. Voir %YTA_STDERR%.
    exit /b 1
)
exit /b 0

:status
if not exist "%PIDDIR%" (
    echo Aucun PID trouve. Lancez demarrer-tout.bat pour demarrer les services.
    exit /b 0
)
call :status_worker "L1_SCHED" "%L1%" "schedule:work"
call :status_worker "L2_QUEUE" "%L2%" "queue:work"
call :status_worker "L2_SCHED" "%L2%" "schedule:work"
call :status_worker "L3_QUEUE" "%L3%" "queue:work"
call :status_worker "L4_SCHED" "%L4%" "schedule:work"
call :status_worker "L4_QUEUE" "%L4%" "queue:work l4-database"
echo.
echo [PROCESSUS] Node.js / Chromium des renderers (si un job est en cours)
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "Get-CimInstance Win32_Process | Where-Object {($_.Name -eq 'node.exe' -and $_.CommandLine -match 'crawler/index.js|render.mjs') -or ($_.Name -match 'chrome|chromium' -and $_.CommandLine -match 'ms-playwright|puppeteer|headless_shell')} | Select-Object ProcessId,ParentProcessId,Name,CommandLine | Format-Table -AutoSize"
echo.
echo Journaux : %LOGDIR%
exit /b 0

:status_worker
set "YTA_ROLE=%~1"
set "YTA_ARTISAN=%~2\artisan"
set "YTA_COMMAND=%~3"
set "YTA_PIDFILE=%PIDDIR%\%~1.pid"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$expected=[char]34 + $env:YTA_ARTISAN + [char]34 + ' ' + $env:YTA_COMMAND; $procId=0; if(Test-Path -LiteralPath $env:YTA_PIDFILE){try{$procId=[int](Get-Content -LiteralPath $env:YTA_PIDFILE -Raw).Trim()}catch{$procId=0}}; if($procId -gt 0){$p=Get-CimInstance Win32_Process -Filter ('ProcessId=' + $procId) -ErrorAction SilentlyContinue; if($p -and $p.Name -ieq 'php.exe' -and $p.CommandLine -like ('*' + $expected + '*')){Write-Host ('[ACTIF] ' + $env:YTA_ROLE + ' PID ' + $procId); exit 0}}; Write-Host ('[ARRETE] ' + $env:YTA_ROLE)"
exit /b 0

:stop
if not exist "%PIDDIR%" (
    echo Aucun processus gere par ce lanceur.
    exit /b 0
)
echo Arret des processus YTautomation demarres par ce lanceur...
call :stop_worker "L2_SCHED" "%L2%" "schedule:work"
call :stop_worker "L2_QUEUE" "%L2%" "queue:work"
call :stop_worker "L3_QUEUE" "%L3%" "queue:work"
call :stop_worker "L4_SCHED" "%L4%" "schedule:work"
call :stop_worker "L4_QUEUE" "%L4%" "queue:work l4-database"
call :stop_worker "L1_SCHED" "%L1%" "schedule:work"
echo.
echo [OK] Processus geres arretes. Apache, MySQL et Ollama restent actifs.
exit /b 0

:stop_worker
set "YTA_ROLE=%~1"
set "YTA_ARTISAN=%~2\artisan"
set "YTA_COMMAND=%~3"
set "YTA_PIDFILE=%PIDDIR%\%~1.pid"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$expected=[char]34 + $env:YTA_ARTISAN + [char]34 + ' ' + $env:YTA_COMMAND; $procId=0; if(Test-Path -LiteralPath $env:YTA_PIDFILE){try{$procId=[int](Get-Content -LiteralPath $env:YTA_PIDFILE -Raw).Trim()}catch{$procId=0}}; if($procId -gt 0){$p=Get-CimInstance Win32_Process -Filter ('ProcessId=' + $procId) -ErrorAction SilentlyContinue; if($p -and $p.Name -ieq 'php.exe' -and $p.CommandLine -like ('*' + $expected + '*')){& taskkill.exe /PID $procId /T /F | Out-Null; Write-Host ('[STOP] ' + $env:YTA_ROLE + ' PID ' + $procId)}else{Write-Host ('[STALE] ' + $env:YTA_ROLE + ' (PID absent ou ne correspondant pas)')}}; Remove-Item -LiteralPath $env:YTA_PIDFILE -Force -ErrorAction SilentlyContinue"
exit /b 0

:logs
if not exist "%LOGDIR%" mkdir "%LOGDIR%" >nul 2>&1
explorer "%LOGDIR%"
exit /b 0

:missing_projects
echo [ERREUR] Un ou plusieurs dossiers Laravel sont absents.
echo Dossiers attendus a la racine :
echo   laravel-1-job-offers-collector
echo   laravel-2-orchestrator
echo   laravel-3-livliv-narration-manager
echo   laravel-4-youtube-uploader
goto :fatal

:dependencies_missing
echo.
echo [ERREUR] Dependances manquantes : le lancement est annule pour eviter une chaine partielle.
echo Verifiez les chemins signales ci-dessus.
echo Installation L1 si necessaire : cd crawler ^&^& npm ci ^&^& npx playwright install chromium
echo Installation L3 si necessaire : cd video-renderer ^&^& npm ci
echo Le modele Realistic-Air, Habibi CLI et les references vocales doivent aussi etre presents.
goto :fatal

:worker_error
echo [ERREUR] Un worker/scheduler n'a pas pu demarrer. Journaux : %LOGDIR%
echo Arret des autres processus demarres par ce BAT pour eviter une chaine partielle.
call :stop
exit /b 1

:usage
echo Usage : demarrer-tout.bat [status^|stop^|logs]
exit /b 1

:fatal
echo.
echo Demarrage annule. Corrigez les prerequis et relancez ce fichier.
exit /b 1
