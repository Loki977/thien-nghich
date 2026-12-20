@echo off
setlocal
cd /d "%~dp0.." || exit /b 1
"tools\.runtime\graphify\Scripts\python.exe" -X utf8 tools\index_game.py %*
