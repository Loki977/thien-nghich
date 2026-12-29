@echo off
setlocal
cd /d "%~dp0"
set "godot=%~dp0..\Luminara-tools\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%godot%" (
  where godot >nul 2>&1 || (echo Can Godot 4.7.2 & pause & exit /b 1)
  set "godot=godot"
)
set "need_import="
if not exist ".godot\imported\relics.png-*.ctex" set "need_import=1"
if not exist ".godot\imported\joints.png-*.ctex" set "need_import=1"
if not exist ".godot\imported\blood.png-*.ctex" set "need_import=1"
if not exist ".godot\imported\WorkSans-Regular.ttf-*.fontdata" set "need_import=1"
if not exist ".godot\imported\Lora-Regular.ttf-*.fontdata" set "need_import=1"
if defined need_import (
  start "" /wait "%godot%" --headless --path "%~dp0." --import
  if errorlevel 1 exit /b 1
)
start "" "%godot%" --path "%~dp0." --resolution 1440x810 --script res://tools/CanhSac/codex.gd -- %*
