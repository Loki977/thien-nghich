@echo off
setlocal
set "PYTHONUTF8=1"
set "PATH=%~dp0tools\.runtime\graphify\Scripts;%PATH%"
"%~dp0tools\.runtime\graphify\Scripts\graphify.exe" %*
