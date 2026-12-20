@echo off
setlocal
set "ROUTER_DASHBOARD=http://127.0.0.1:20128/dashboard"
set "ROUTER_CLI=%APPDATA%\npm\9router.cmd"

call :router_ready
if not errorlevel 1 goto :open_dashboard

if not exist "%ROUTER_CLI%" (
    echo Khong tim thay 9Router tai "%ROUTER_CLI%".
    goto :fail
)

where.exe node.exe >nul 2>&1
if errorlevel 1 (
    echo Khong tim thay Node.js trong PATH.
    goto :fail
)

echo Dang khoi dong 9Router...
start "9Router" /min "%ROUTER_CLI%" --host 127.0.0.1 --port 20128 --tray --no-browser --skip-update
if errorlevel 1 goto :fail

for /l %%I in (1,1,25) do (
    call :router_ready
    if not errorlevel 1 goto :open_dashboard
    timeout.exe /t 1 /nobreak >nul
)

echo 9Router chua phan hoi tren cong 20128.
goto :fail

:open_dashboard
start "" "%ROUTER_DASHBOARD%"
exit /b %errorlevel%

:router_ready
curl.exe --noproxy "*" --silent --fail --location --max-time 2 "%ROUTER_DASHBOARD%" | findstr.exe /i /c:"<title>9Router" >nul
exit /b %errorlevel%

:fail
pause
exit /b 1
