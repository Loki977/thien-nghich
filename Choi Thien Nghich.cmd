@echo off
setlocal
set "godot=%~dp0..\Luminara-tools\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%godot%" (
  echo Can Godot 4.7.2. Hay mo project.godot trong Godot.
  pause
  exit /b 1
)
if not exist "%~dp0.godot\imported\canopy.png-*.ctex" (
  start "" /wait "%godot%" --headless --path "%~dp0." --import
  if errorlevel 1 exit /b 1
)
start "" "%godot%" --path "%~dp0."
