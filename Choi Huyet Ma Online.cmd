@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -File "tests\online\check.ps1" -Mode play
if errorlevel 1 pause
