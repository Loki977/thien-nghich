@echo off
setlocal
cd /d "%~dp0"
set "godot=%~dp0..\Luminara-tools\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%godot%" set "godot=godot"
start "" "%godot%" --path . res://hero/slash_lab.tscn -- test
