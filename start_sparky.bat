@echo off
title Sparky
cd /d "%~dp0"
where py >nul 2>nul
if %errorlevel%==0 (
  py -3 sparky.py
) else (
  python sparky.py
)
echo.
echo Sparky stopped. Press any key to close this window.
pause >nul
