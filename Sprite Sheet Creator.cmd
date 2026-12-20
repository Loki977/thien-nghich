@echo off
setlocal
cd /d "%~dp0tools\sprite-sheet-creator-master" || exit /b 1
set "NEXT_TELEMETRY_DISABLED=1"
echo http://127.0.0.1:3040
node node_modules\next\dist\bin\next start -H 127.0.0.1 -p 3040
