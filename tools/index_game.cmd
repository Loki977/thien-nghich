@echo off
setlocal
cd /d "%~dp0.." || exit /b 1
rem Relocated runtimes may have a broken minor-version junction.
if not exist "%~dp0.runtime\python\cpython-3.12-windows-x86_64-none\python.exe" (
  for /d %%P in ("%~dp0.runtime\python\cpython-3.12.*-windows-x86_64-none") do if exist "%%~fP\python.exe" (
    set "PYTHONPATH=%~dp0.runtime\graphify\Lib\site-packages"
    "%%~fP\python.exe" -X utf8 tools\index_game.py %*
    exit /b
  )
)
"tools\.runtime\graphify\Scripts\python.exe" -X utf8 tools\index_game.py %*
