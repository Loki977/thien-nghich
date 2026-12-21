@echo off
setlocal
set "godot=%~dp0..\Luminara-tools\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%godot%" (
  echo Can Godot 4.7.2. Hay mo project.godot trong Godot.
  pause
  exit /b 1
)
set "need_import="
for %%i in (gate dais loading ranks kitten white_dragon thien_nghich) do if not exist "%~dp0.godot\imported\%%i.png-*.ctex" set "need_import=1"
if not exist "%~dp0.godot\imported\VT323-Regular.ttf-*.fontdata" set "need_import=1"
if not exist "%~dp0.godot\imported\yao.png-*.ctex" set "need_import=1"
if not exist "%~dp0.godot\imported\woods.mp3-*.mp3str" set "need_import=1"
if not exist "%~dp0.godot\imported\son_quy.png-*.ctex" set "need_import=1"
if not exist "%~dp0.godot\imported\arts.png-*.ctex" set "need_import=1"
if not exist "%~dp0.godot\imported\relics.png-*.ctex" set "need_import=1"
if not exist "%~dp0.godot\imported\ascend.efkefc-*.res" set "need_import=1"
if not exist "%~dp0.godot\extension_list.cfg" set "need_import=1"
if defined need_import (
  start "" /wait "%godot%" --headless --path "%~dp0." --import
  if errorlevel 1 exit /b 1
)
start "" "%godot%" --path "%~dp0." --script res://tools/CanhSac/play.gd %*

