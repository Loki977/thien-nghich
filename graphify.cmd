@echo off
setlocal
set "PYTHONUTF8=1"
set "PATH=%~dp0tools\.runtime\graphify\Scripts;%PATH%"
rem Relocated runtimes may have a broken minor-version junction.
if not exist "%~dp0tools\.runtime\python\cpython-3.12-windows-x86_64-none\python.exe" (
  for /d %%P in ("%~dp0tools\.runtime\python\cpython-3.12.*-windows-x86_64-none") do if exist "%%~fP\python.exe" (
    set "PYTHONPATH=%~dp0tools\.runtime\graphify\Lib\site-packages"
    "%%~fP\python.exe" -X utf8 -m graphify %*
    exit /b
  )
)
"%~dp0tools\.runtime\graphify\Scripts\graphify.exe" %*
