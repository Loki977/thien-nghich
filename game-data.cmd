@echo off
setlocal
cd /d "%~dp0"
set "godot=%~dp0..\Luminara-tools\godot\Godot_v4.7.2-stable_win64_console.exe"
if not exist "%godot%" set "godot=godot"
"%godot%" --headless --path . --script res://tools/CanhSac/editor_cli.gd -- %*
exit /b %errorlevel%
