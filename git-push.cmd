@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
if not exist ".git" goto :blocked
git symbolic-ref --quiet --short HEAD || goto :blocked
git remote get-url origin >nul || exit /b 1
for %%S in (MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-apply rebase-merge sequencer) do if exist ".git\%%S" goto :blocked
git diff --quiet --diff-filter=U || goto :blocked

rem These launchers and local environment files stay on this machine.
git diff --cached --quiet -- ":(icase,glob)**/.env" ":(icase,glob)**/.env.*" ":(icase)git-pull.cmd" ":(icase)git-push.cmd"
if errorlevel 1 (
    echo Hay bo file .env hoac hai file lenh Git khoi staging truoc khi day.
    exit /b 1
)
git add -A -- . ":(exclude,icase,glob)**/.env" ":(exclude,icase,glob)**/.env.*" ":(exclude,icase)git-pull.cmd" ":(exclude,icase)git-push.cmd" || exit /b 1
git diff --cached --quiet
if errorlevel 2 exit /b 1
if errorlevel 1 (
    git commit -m "Cap nhat Thien Nghich %date% %time:~0,8%" || exit /b 1
)
git -c push.default=simple -c push.autoSetupRemote=true push origin
if errorlevel 1 (
    echo Chua day duoc. Commit van o may. Kiem tra git status va thong bao tren.
    exit /b 1
)
echo Da day len origin.
exit /b 0

:blocked
echo Kiem tra git status. Can dung thu muc du an, dung nhanh va xu ly xong xung dot.
exit /b 1
