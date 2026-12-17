@echo off
setlocal EnableExtensions EnableDelayedExpansion
title YTautomation - Launcher

rem ============================================================
rem  YTautomation - demarrage complet en un clic
rem    - Apache (XAMPP) + MySQL, qui servent les vhosts
rem      l1/l2/l3.ytauto.local (aucun artisan serve supplementaire)
rem    - Ollama (11434), TTS locaux : Realistic-Air (FR, CLI) et Habibi MAR (AR, CLI)
rem    - Workers : L1 scheduler, L2 queue, L2 scheduler, L3 queue UNIQUE,
rem      L4 scheduler et L4 queue YouTube (lances en arriere-plan,
rem      fenetres cachees + fichier PID), dans cet ordre : L1 -> L2 -> L3 -> L4
rem    - Surveillant : WATCHDOG_YTAUTO.ps1 verifie les 6 PIDs chaque minute
rem      et relance ceux qui sont morts (sans jamais creer de 2e worker L3).
rem    - Controle HTTP + ouverture navigateur au demarrage complet.
rem  Usage : demarrer-tout.bat          -> tout demarrer + surveillant
rem          demarrer-tout.bat queues   -> workers + surveillant seulement
rem          demarrer-tout.bat stop     -> arreter serveurs, workers ET surveillant
rem ============================================================

set "ROOT=%~dp0"
set "PHP=C:\xampp\php\php.exe"
if not exist "%PHP%" set "PHP=php"

set "OLLAMA_EXE=%LOCALAPPDATA%\Programs\Ollama\ollama.exe"
set "HABIBI_CLI=C:\AI-TTS\habibi-env\Scripts\habibi-tts_infer-cli.exe"
set "REALISTICAIR_PY=C:\AI-TTS\realistic-air\realistic-air-env\Scripts\python.exe"

if /I "%~1"=="stop" goto :stop
if /I "%~1"=="queues" goto :queues

if not exist "%ROOT%laravel-1-job-offers-collector\artisan" goto :missing
if not exist "%ROOT%laravel-2-orchestrator\artisan" goto :missing
if not exist "%ROOT%laravel-3-livliv-narration-manager\artisan" goto :missing
if not exist "%ROOT%laravel-4-youtube-uploader\artisan" goto :missing

echo.
echo === 1/5 Services Windows (Apache, MySQL) ===
netstat -ano | findstr /R /C:":80 .*LISTENING" >nul
if not errorlevel 1 (
    echo [OK] Apache deja actif
) else (
    echo [i] Apache arrete - demarrage XAMPP...
    call :bg_cmd "C:\xampp" "apache_start.bat"
    ping -n 5 127.0.0.1 >nul
)
call :ensure_mysql

echo.
echo === 2/5 Nettoyage des caches de configuration ===
rem Un config:cache perime est la cause classique du 500/502 au demarrage.
for %%D in ("%ROOT%laravel-1-job-offers-collector" "%ROOT%laravel-2-orchestrator" "%ROOT%laravel-3-livliv-narration-manager" "%ROOT%laravel-4-youtube-uploader") do (
    pushd "%%~D"
    "%PHP%" artisan config:clear >nul 2>&1
    "%PHP%" artisan route:clear  >nul 2>&1
    popd
    echo [OK] caches effaces : %%~nxD
)

echo.
echo === 3/5 Services IA ===
netstat -ano | findstr /R /C:":11434 .*LISTENING" >nul
if not errorlevel 1 (
    echo [OK] Ollama deja actif sur 11434
) else (
    echo [i] Ollama absent - demarrage...
    if exist "%OLLAMA_EXE%" powershell -NoProfile -Command "Start-Process -FilePath '%OLLAMA_EXE%' -ArgumentList 'serve' -WindowStyle Hidden"
)
if exist "%REALISTICAIR_PY%" echo [i] Realistic-Air FR detecte (CLI local, aucun serveur a lancer).
if exist "%HABIBI_CLI%" echo [i] Habibi TTS MAR detecte (CLI, aucun serveur a lancer).

echo.
echo === 4/5 Sites Laravel ===
echo [i] Servis par Apache (vhosts l1/l2/l3.ytauto.local) - aucun artisan serve.
netstat -ano | findstr /R /C:":80 .*LISTENING" >nul
if errorlevel 1 echo [ATTENTION] Apache ne repond pas - les sites seront indisponibles.

echo.
echo === 5/5 Workers Laravel (ordre : L1 - L2 - L3 - L4) ===
where node >nul 2>&1 && (echo [OK] Node.js detecte ^(rendu video^)) || (echo [ATTENTION] Node.js absent du PATH - le rendu echouera.)
if not exist "%ROOT%laravel-3-livliv-narration-manager\video-renderer\node_modules" echo [ATTENTION] npm install manquant dans video-renderer
rem L1 produit les offres, L2 les scripts, L3 fabrique LES VIDEOS UNE PAR UNE,
rem L4 synchronise et (des que la pause levee) publie. Un seul worker L3.
call :start_worker "L1 - Scheduler (crawl 15 min)" "%ROOT%laravel-1-job-offers-collector" "artisan schedule:work" YT_L1_SCHED
call :start_worker "L2 - Queue pipeline" "%ROOT%laravel-2-orchestrator" "artisan queue:work --queue=default --tries=1" YT_L2_QUEUE
call :start_worker "L2 - Scheduler" "%ROOT%laravel-2-orchestrator" "artisan schedule:work" YT_L2_SCHED
call :start_worker "L3 - Queue TTS/render" "%ROOT%laravel-3-livliv-narration-manager" "artisan queue:work --queue=default --timeout=43200 --tries=1" YT_L3_QUEUE
rem YT_L3_QUEUE_2 retire : deux workers L3 lancaient TTS FR et rendu AR en
rem parallele (machine saturee, video par video impossible). Un seul worker.
call :start_worker "L4 - Scheduler (sync/select)" "%ROOT%laravel-4-youtube-uploader" "artisan schedule:work" YT_L4_SCHED
call :start_worker "L4 - Queue upload YouTube" "%ROOT%laravel-4-youtube-uploader" "artisan queue:work l4-database --timeout=3600 --tries=5" YT_L4_QUEUE
rem L6 - analytics/autonomie : hors chaine L1-L4 d'origine, supervise ici (1 scheduler + 2 files).
call :start_worker "L6 - Scheduler (analytics/autonomie)" "%ROOT%laravel-6-analytics-intelligence" "artisan schedule:work" YT_L6_SCHED
call :start_worker "L6 - Queue default" "%ROOT%laravel-6-analytics-intelligence" "artisan queue:work l6-database --queue=l6-default --sleep=3 --tries=3 --timeout=600" YT_L6_QUEUE_DEFAULT
call :start_worker "L6 - Queue cpu" "%ROOT%laravel-6-analytics-intelligence" "artisan queue:work l6-database --queue=l6-cpu --sleep=3 --tries=3 --timeout=900" YT_L6_QUEUE_CPU

echo.
echo === Controle de sante + surveillant ===
call :health
call :start_watchdog

echo.
echo   Sites        : http://l1.ytauto.local ^| http://l2.ytauto.local ^| http://l3.ytauto.local ^| http://l4.ytauto.local
echo   TTS          : Realistic-Air "francais1" (fr) ^| Habibi MAR "arab1" (ar)
echo   Arreter      : demarrer-tout.bat stop
echo.
explorer "http://l2.ytauto.local"
exit /b 0

rem ------------------------------------------------------------ workers only
:queues
rem Ordre de la chaine : L1 (offres) -> L2 (scripts) -> L3 (videos 1 par 1) -> L4.
call :start_worker "L1 - Scheduler (crawl 15 min)" "%ROOT%laravel-1-job-offers-collector" "artisan schedule:work" YT_L1_SCHED
call :start_worker "L2 - Queue pipeline" "%ROOT%laravel-2-orchestrator" "artisan queue:work --queue=default --tries=1" YT_L2_QUEUE
call :start_worker "L2 - Scheduler" "%ROOT%laravel-2-orchestrator" "artisan schedule:work" YT_L2_SCHED
call :start_worker "L3 - Queue TTS/render" "%ROOT%laravel-3-livliv-narration-manager" "artisan queue:work --queue=default --timeout=43200 --tries=1" YT_L3_QUEUE
rem YT_L3_QUEUE_2 retire : deux workers L3 lancaient TTS FR et rendu AR en
rem parallele (machine saturee, video par video impossible). Un seul worker.
call :start_worker "L4 - Scheduler (sync/select)" "%ROOT%laravel-4-youtube-uploader" "artisan schedule:work" YT_L4_SCHED
call :start_worker "L4 - Queue upload YouTube" "%ROOT%laravel-4-youtube-uploader" "artisan queue:work l4-database --timeout=3600 --tries=5" YT_L4_QUEUE
rem L6 - analytics/autonomie : hors chaine L1-L4 d'origine, supervise ici (1 scheduler + 2 files).
call :start_worker "L6 - Scheduler (analytics/autonomie)" "%ROOT%laravel-6-analytics-intelligence" "artisan schedule:work" YT_L6_SCHED
call :start_worker "L6 - Queue default" "%ROOT%laravel-6-analytics-intelligence" "artisan queue:work l6-database --queue=l6-default --sleep=3 --tries=3 --timeout=600" YT_L6_QUEUE_DEFAULT
call :start_worker "L6 - Queue cpu" "%ROOT%laravel-6-analytics-intelligence" "artisan queue:work l6-database --queue=l6-cpu --sleep=3 --tries=3 --timeout=900" YT_L6_QUEUE_CPU
call :start_watchdog
echo Workers L1/L2/L3/L4 et surveillant relances (L3 unique).
exit /b 0

rem ------------------------------------------------------------ stop
:stop
echo Arret des workers artisan (queue/schedule) puis des serveurs 8010-8012...
rem Tue aussi les fenetres cmd qui les hebergent (anciennes fenetres visibles
rem comme nouveaux wrappers caches), sinon elles restent ouvertes.
powershell -NoProfile -Command ^
  "Get-CimInstance Win32_Process | Where-Object { ($_.Name -eq 'php.exe' -and $_.CommandLine -match 'artisan (queue:work|schedule:work|serve)') -or ($_.Name -eq 'cmd.exe' -and $_.CommandLine -match 'artisan (queue:work|schedule:work|serve)') -or ($_.Name -eq 'cmd.exe' -and $_.CommandLine -match 'YT_[A-Z0-9_]+=1') -or ($_.Name -eq 'powershell.exe' -and $_.CommandLine -match 'WATCHDOG_YTAUTO') } | ForEach-Object { try { Stop-Process -Id $_.ProcessId -Force -ErrorAction Stop; Write-Host ('[stop] PID ' + $_.ProcessId) } catch { } }"
for %%F in (
    "%ROOT%laravel-1-job-offers-collector\storage\app\worker-*.pid"
    "%ROOT%laravel-2-orchestrator\storage\app\worker-*.pid"
    "%ROOT%laravel-3-livliv-narration-manager\storage\app\worker-*.pid"
    "%ROOT%laravel-4-youtube-uploader\storage\app\worker-*.pid"
    "%ROOT%laravel-3-livliv-narration-manager\storage\app\worker-YT_WATCHDOG.pid"
) do del /q "%%~F" >nul 2>&1
rem `artisan serve` laisse un enfant `php -S` qui garde le port : on le libere aussi.
for %%P in (8010 8011 8012) do (
    for /f "tokens=5" %%A in ('netstat -ano ^| findstr /R /C:":%%P .*LISTENING"') do (
        taskkill /PID %%A /F >nul 2>&1
    )
)
echo Fait. Apache/MySQL/Ollama restent geres par leurs services.
exit /b 0

rem ------------------------------------------------------------ helpers
:ensure_mysql
netstat -ano | findstr /R /C:":3306 .*LISTENING" >nul
if not errorlevel 1 ( echo [OK] MySQL deja actif & exit /b 0 )
echo [i] MySQL arrete - demarrage XAMPP...
if exist "C:\xampp\mysql_start.bat" call :bg_cmd "C:\xampp" "mysql_start.bat"
set /a tries=0
:mysql_wait
ping -n 2 127.0.0.1 >nul
netstat -ano | findstr /R /C:":3306 .*LISTENING" >nul && exit /b 0
set /a tries+=1
if !tries! lss 30 goto :mysql_wait
echo [ATTENTION] MySQL ne repond pas - les workers risquent d'echouer.
exit /b 1

:start_worker
rem Fenetre cachee + fichier PID : detecte aussi les anciens workers restes ouverts.
set "WPID=%~2\storage\app\worker-%~4.pid"
if exist "%WPID%" (
    set "WOLDPID="
    for /f "usebackq delims=" %%P in ("%WPID%") do set "WOLDPID=%%P"
    rem Le PID peut venir d'un worker deja vivant sans marqueur d'environnement
    rem (reprise manuelle apres incident) : on le reconnait aussi a sa ligne de
    rem commande complete (ex. "artisan schedule:work"), sinon on recree un doublon.
    powershell -NoProfile -Command "$p = $null; try { $p = Get-CimInstance Win32_Process -Filter ('ProcessId=' + '!WOLDPID!') -ErrorAction Stop } catch { }; if ($p -and ($p.CommandLine -like '*%~4=1*' -or $p.CommandLine -like '*%~3*')) { exit 1 } else { exit 0 }"
    if errorlevel 1 ( echo [OK] deja actif : %~1 & exit /b 0 )
    del "%WPID%" >nul 2>&1
)
powershell -NoProfile -Command "$p = Start-Process -FilePath 'cmd.exe' -ArgumentList '/c','set %~4=1&& %PHP% %~3' -WorkingDirectory '%~2' -WindowStyle Hidden -PassThru; Set-Content -LiteralPath '%WPID%' -Value $p.Id -Encoding ascii"
echo [OK] demarre en arriere-plan : %~1
ping -n 2 127.0.0.1 >nul
exit /b 0

:bg_cmd
rem %1 = dossier de travail, %2 = ligne de commande ; aucune fenetre.
powershell -NoProfile -Command "Start-Process -FilePath 'cmd.exe' -ArgumentList '/c','%~2' -WorkingDirectory '%~1' -WindowStyle Hidden"
exit /b 0

:start_watchdog
rem Une seule copie du surveillant. Il verifie les PIDs chaque minute et
rem rappele `demarrer-tout.bat queues` (idempotent) si un worker est mort.
rem Le script ps1 possede aussi son propre verrou singleton : si deux copies
rem demarrent en meme temps, la plus recente s'arrete immediatement.
set "WPID=%ROOT%laravel-3-livliv-narration-manager\storage\app\worker-YT_WATCHDOG.pid"
if exist "%WPID%" (
    set "WOLDPID="
    for /f "usebackq delims=" %%P in ("%WPID%") do set "WOLDPID=%%P"
    powershell -NoProfile -Command "$p = $null; try { $p = Get-CimInstance Win32_Process -Filter ('ProcessId=' + '!WOLDPID!') -ErrorAction Stop } catch { }; if ($p -and $p.CommandLine -like '*WATCHDOG_YTAUTO*') { exit 1 } else { exit 0 }"
    if errorlevel 1 ( echo [OK] surveillant deja actif & exit /b 0 )
    del "%WPID%" >nul 2>&1
)
powershell -NoProfile -Command "$p = Start-Process -FilePath 'powershell.exe' -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File','%~dp0WATCHDOG_YTAUTO.ps1' -WorkingDirectory '%~dp0' -WindowStyle Hidden -PassThru; Set-Content -LiteralPath '%WPID%' -Value $p.Id -Encoding ascii"
echo [OK] surveillant L1-L4 demarre en arriere-plan.
exit /b 0

:health
powershell -NoProfile -Command ^
  "$targets = @('http://l1.ytauto.local','http://l2.ytauto.local','http://l3.ytauto.local','http://l4.ytauto.local'); foreach($u in $targets){ $ok=$false; for($i=0;$i -lt 20;$i++){ try { $r=Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 4; if($r.StatusCode -lt 500){ Write-Host ('[OK]   ' + $u + ' -> ' + $r.StatusCode); $ok=$true; break } } catch { }; Start-Sleep -Milliseconds 800 }; if(-not $ok){ Write-Host ('[FAIL] ' + $u + ' : verifier la fenetre correspondante') } }"
exit /b 0

:missing
echo [ERREUR] Un des trois projets est introuvable dans "%ROOT%"
echo          Attendu : laravel-1-job-offers-collector, laravel-2-orchestrator,
echo                    laravel-3-livliv-narration-manager, laravel-4-youtube-uploader
pause
exit /b 1
