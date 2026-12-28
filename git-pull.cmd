@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
if not exist ".git" exit /b 1
git symbolic-ref --quiet --short HEAD || exit /b 1
git pull --ff-only --no-rebase --no-autostash
if errorlevel 1 (
    echo Chua cap nhat duoc. Kiem tra git status va thong bao tren.
    exit /b 1
)
echo Da cap nhat tu nhanh dang theo doi.
exit /b 0
