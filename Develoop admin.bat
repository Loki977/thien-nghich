@echo off
setlocal
cd /d "%~dp0"
set "godot=%~dp0..\Luminara-tools\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%godot%" (
  where godot >nul 2>&1 || (echo Can Godot 4.7.2 & pause & exit /b 1)
  set "godot=godot"
)
if not exist ".godot\imported\relics.png-*.ctex" (
  start "" /wait "%godot%" --headless --path "%~dp0." --import
  if errorlevel 1 exit /b 1
)
start "" "%godot%" --path "%~dp0." --resolution 1440x810 --script res://tools/CanhSac/codex.gd
