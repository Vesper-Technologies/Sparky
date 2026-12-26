@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Sparky Uninstall
cd /d "%~dp0"

set "DRY_RUN="
if /i "%~1"=="--dry-run" set "DRY_RUN=1"

echo.
echo ========================================
echo             Sparky uninstaller
echo ========================================
echo.
echo This removes Sparky's local files. Shared installs such as Python,
echo pip packages, Unsloth and ffmpeg are left alone.
echo.
echo  1. Full uninstall - app, model, settings, memory and reminders
echo  2. Remove app and model - keep settings, memory and reminders
echo  3. Cancel
echo.

if defined DRY_RUN (
    set "MODE=1"
    echo Dry run: nothing will be deleted.
    goto :confirm
)
set /p "MODE=Choose 1, 2 or 3: "
if not defined MODE set "MODE=3"
if "%MODE%"=="3" goto :cancelled
if not "%MODE%"=="1" if not "%MODE%"=="2" goto :cancelled

:confirm
if not defined DRY_RUN (
    echo.
    echo Type UNINSTALL to confirm the chosen removal. Anything else cancels.
    set /p "CONFIRM=Confirmation: "
    if /i not "!CONFIRM!"=="UNINSTALL" goto :cancelled
)

echo.
if defined DRY_RUN (
    echo Files that would be removed:
) else (
    echo Removing Sparky...
)

call :remove_dir "model"
call :remove_dir "assets"
call :remove_dir "release"
call :remove_dir "__pycache__"
call :remove_file "sparky.py"
call :remove_file "persona.txt"
call :remove_file "requirements.txt"
call :remove_file "README.md"
call :remove_file "SECURITY.md"
call :remove_file "start_sparky.bat"
call :remove_file ".gitignore"
call :remove_file ".gitattributes"
for %%F in ("%~dp0*.pyc") do call :remove_file "%%~nxF"
for %%F in ("%~dp0*.part") do call :remove_file "%%~nxF"

if "%MODE%"=="1" (
    call :remove_file "settings.json"
    call :remove_file "memory.json"
    call :remove_file "reminders.json"
) else (
    echo Keeping settings.json, memory.json and reminders.json.
)

echo.
echo Removing uninstall.bat last...
if defined DRY_RUN (
    echo [dry-run] uninstall.bat
) else (
    start "" /b powershell -NoProfile -WindowStyle Hidden -Command "Start-Sleep -Milliseconds 1200; Remove-Item -LiteralPath '%~f0' -Force" >nul 2>&1
)
echo.
if defined DRY_RUN (
    echo Dry run complete. Nothing was removed.
) else (
    echo Sparky files removed.
    echo Shared Python packages, Unsloth and ffmpeg were left installed.
    echo If this folder is now empty, you can delete it.
)
echo.
if not defined DRY_RUN pause >nul
exit /b 0

:remove_file
if not exist "%~dp0%~1" exit /b 0
if defined DRY_RUN (
    echo [dry-run] %~1
) else (
    echo   %~1
    del /f /q "%~dp0%~1" >nul 2>&1
)
exit /b 0

:remove_dir
if not exist "%~dp0%~1" exit /b 0
if defined DRY_RUN (
    echo [dry-run] %~1\
) else (
    echo   %~1\
    rmdir /s /q "%~dp0%~1" >nul 2>&1
)
exit /b 0

:cancelled
echo.
echo Cancelled. Nothing was removed.
if not defined DRY_RUN pause >nul
exit /b 0
