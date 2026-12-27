@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Sparky Setup
cd /d "%~dp0"

set "PY="
set "PYVER=unknown"
set "PKG_STATUS=unknown"
set "PKG_IMPORT=import discord, openai.resources.chat, pypdf"
set "UNSLOTH_STATUS=unknown"
set "FFMPEG_STATUS=unknown"
set "MODEL_STATUS=unknown"
set "PS_STATUS=unknown"
set "FFMPEG_DIR="
set "FFMPEG_EXE="
set "WINGET_OK="
where winget >nul 2>&1 && set "WINGET_OK=1"

echo.
echo ========================================
echo            Sparky first-launch setup
echo ========================================

call :progress 1 6 "Python runtime"
call :find_python
if defined PY (
    set "PYVER="
    for /f "delims=" %%V in ('%PY% -c "import sys; print(sys.version.split()[0])" 2^>nul') do set "PYVER=%%V"
    if not defined PYVER set "PY="
)
if not defined PY (
    if defined WINGET_OK (
        echo Python not found. Installing Python 3.13 with winget...
        winget install --id Python.Python.3.13 -e --silent --disable-interactivity --accept-source-agreements --accept-package-agreements
        call :find_python
    )
)
if not defined PY (
    echo.
    echo ERROR: Python 3.10+ is required. Install it from https://www.python.org/downloads/
    goto :fail
)
set "PYVER="
for /f "delims=" %%V in ('%PY% -c "import sys; print(sys.version.split()[0])" 2^>nul') do set "PYVER=%%V"
%PY% -c "import sys; raise SystemExit(0 if sys.version_info >= (3,10) else 1)" >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python 3.10 or newer is required. Found: !PYVER!
    goto :fail
)
echo Python: !PYVER!

call :progress 2 6 "Python packages"
%PY% -c "%PKG_IMPORT%" >nul 2>&1
if errorlevel 1 (
    set "PKG_STATUS=installing"
    echo Installing Python packages...
    %PY% -m pip install --disable-pip-version-check --progress-bar on -r "%~dp0requirements.txt"
    if errorlevel 1 (
        echo ERROR: Python package installation failed.
        goto :fail
    )
    set "PKG_STATUS=installed"
) else (
    set "PKG_STATUS=present"
)
%PY% -c "%PKG_IMPORT%" >nul 2>&1
if errorlevel 1 (
    echo Repairing a broken Python package install...
    %PY% -m pip install --disable-pip-version-check --progress-bar on --force-reinstall -r "%~dp0requirements.txt"
    if errorlevel 1 (
        echo ERROR: Python package repair failed.
        goto :fail
    )
    set "PKG_STATUS=repaired"
)
%PY% -c "%PKG_IMPORT%" >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python packages are still missing or broken.
    goto :fail
)
echo Packages: !PKG_STATUS!

call :progress 3 6 "Unsloth and llama.cpp"
call :check_unsloth
if not defined UNSLOTH_STATUS (
    echo Unsloth is missing or broken. Installing/repairing it...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://unsloth.ai/install.ps1 | iex"
    call :check_unsloth
    if defined UNSLOTH_STATUS set "UNSLOTH_STATUS=installed"
)
if not defined UNSLOTH_STATUS (
    echo ERROR: Unsloth is required and its install still looks broken.
    goto :fail
)
echo Unsloth: !UNSLOTH_STATUS!

call :progress 4 6 "ffmpeg"
call :find_ffmpeg
if not defined FFMPEG_DIR (
    if defined WINGET_OK (
        echo ffmpeg not found. Installing it with winget...
        winget install --id Gyan.FFmpeg -e --silent --disable-interactivity --accept-source-agreements --accept-package-agreements
        call :find_ffmpeg
    )
)
if defined FFMPEG_DIR (
    set "PATH=!FFMPEG_DIR!;!PATH!"
    set "LLAMA_ARG_VIDEO_FFMPEG_DIR=!FFMPEG_DIR!"
    set "FFMPEG_STATUS=present"
) else (
    set "FFMPEG_STATUS=optional missing"
)
echo ffmpeg: !FFMPEG_STATUS!

call :progress 5 6 "Model files and Hugging Face download"
if not exist "%~dp0model" mkdir "%~dp0model"
call :check_model
if not defined MODEL_FOUND (
    echo Main GGUF model not found. Downloading from Hugging Face...
    call :download "https://huggingface.co/LiquidAI/LFM3-Omni-2B-GGUF/resolve/main/LFM3-Omni-2B-BF16.gguf?download=true" "%~dp0model\LFM3-Omni-2B-BF16.gguf" "3466628608"
    if errorlevel 1 goto :fail
    set "MODEL_STATUS=downloaded"
) else (
    set "MODEL_STATUS=present"
)
call :check_mmproj
if not defined MMPROJ_FOUND (
    echo mmproj file not found. Downloading from Hugging Face...
    call :download "https://huggingface.co/LiquidAI/LFM3-Omni-2B-GGUF/resolve/main/mmproj-LFM3-Omni-2B-F16.gguf?download=true" "%~dp0model\mmproj-LFM3-Omni-2B-F16.gguf" "949841248"
    if errorlevel 1 goto :fail
)
echo Model: !MODEL_STATUS!

where powershell >nul 2>&1 && set "PS_STATUS=present" || set "PS_STATUS=missing"
call :write_status
if /i "%~1"=="--check" (
    echo.
    echo Setup checks complete.
    exit /b 0
)

call :progress 6 6 "Starting Sparky"
echo Starting Sparky...
%PY% "%~dp0sparky.py"
set "EXITCODE=%ERRORLEVEL%"
echo.
echo Sparky stopped (exit code !EXITCODE!). Press any key to close this window.
pause >nul
exit /b !EXITCODE!

:check_unsloth
set "UNSLOTH_STATUS="
where unsloth >nul 2>&1
if errorlevel 1 (
    if exist "%USERPROFILE%\.unsloth\studio\bin\unsloth.exe" set "PATH=%USERPROFILE%\.unsloth\studio\bin;!PATH!"
)
where unsloth >nul 2>&1
if errorlevel 1 exit /b 0
unsloth --help >nul 2>&1
if errorlevel 1 (
    echo Unsloth installation is broken.
    exit /b 0
)
set "UNSLOTH_STATUS=present"
exit /b 0

:find_python
set "PY="
where py >nul 2>&1
if not errorlevel 1 (
    set "PY=py -3"
    exit /b 0
)
where python >nul 2>&1
if not errorlevel 1 (
    set "PY=python"
    exit /b 0
)
for /d %%D in ("%LocalAppData%\Programs\Python\Python3*") do (
    if exist "%%~fD\python.exe" (
        set "PATH=%%~fD;!PATH!"
        set "PY=python"
    )
)
if defined PY exit /b 0
for /d %%D in ("%ProgramFiles%\Python3*") do (
    if exist "%%~fD\python.exe" (
        set "PATH=%%~fD;!PATH!"
        set "PY=python"
    )
)
exit /b 0

:find_ffmpeg
set "FFMPEG_DIR="
set "FFMPEG_EXE="
where ffmpeg >nul 2>&1
if not errorlevel 1 (
    for /f "delims=" %%F in ('where ffmpeg') do (
        if not defined FFMPEG_EXE (
            set "FFMPEG_EXE=%%F"
            set "FFMPEG_DIR=%%~dpF"
        )
    )
    exit /b 0
)
for /f "delims=" %%F in ('powershell -NoProfile -Command "$f=Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages') -Recurse -Filter ffmpeg.exe -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName; if ($f) { $f }" 2^>nul') do (
    set "FFMPEG_EXE=%%F"
    set "FFMPEG_DIR=%%~dpF"
)
exit /b 0

:check_model
set "MODEL_FOUND="
for /f "delims=" %%F in ('dir /b /a-d "%~dp0model\*.gguf" 2^>nul') do (
    echo %%F | findstr /i /c:"mmproj" >nul || set "MODEL_FOUND=%%F"
)
exit /b 0

:check_mmproj
set "MMPROJ_FOUND="
for /f "delims=" %%F in ('dir /b /a-d "%~dp0model\mmproj-*.gguf" 2^>nul') do set "MMPROJ_FOUND=%%F"
exit /b 0

:download
set "URL=%~1"
set "DEST=%~2"
set "EXPECTED=%~3"
set "PART=%DEST%.part"
echo Downloading %~nx2 ...
echo.
where curl >nul 2>&1
if errorlevel 1 goto :download_powershell
curl.exe -L --fail --retry 3 --progress-bar -C - -o "%PART%" "%URL%"
if errorlevel 1 (
    echo Download failed.
    exit /b 1
)
move /y "%PART%" "%DEST%" >nul
if not exist "%DEST%" exit /b 1
if not "%EXPECTED%"=="" (
    if not "%~z2"=="%EXPECTED%" (
        echo ERROR: downloaded file has the wrong size.
        del "%DEST%" >nul 2>&1
        exit /b 1
    )
)
exit /b 0

:download_powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='Continue'; Invoke-WebRequest -Uri '%URL%' -OutFile '%PART%'"
if errorlevel 1 exit /b 1
move /y "%PART%" "%DEST%" >nul
if not exist "%DEST%" exit /b 1
if not "%EXPECTED%"=="" (
    if not "%~z2"=="%EXPECTED%" (
        echo ERROR: downloaded file has the wrong size.
        del "%DEST%" >nul 2>&1
        exit /b 1
    )
)
exit /b 0

:write_status
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p='%~dp0settings.json'; if ((Test-Path -LiteralPath $p) -and ((Get-Item -LiteralPath $p).Length -gt 0)) { try { $s=Get-Content -LiteralPath $p -Raw | ConvertFrom-Json } catch { $s=[pscustomobject]@{} } } else { $s=[pscustomobject]@{} }; $d=[pscustomobject]@{ checked_at=(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'); python='%PYVER%'; packages=[pscustomobject]@{ 'discord.py'='%PKG_STATUS%'; openai='%PKG_STATUS%'; pypdf='%PKG_STATUS%' }; external=[pscustomobject]@{ unsloth='%UNSLOTH_STATUS%'; llama_cpp='bundled with Unsloth'; ffmpeg='%FFMPEG_STATUS%'; model='%MODEL_STATUS%'; powershell='%PS_STATUS%' } }; $s | Add-Member -Force -NotePropertyName dependencies -NotePropertyValue $d; $json=$s | ConvertTo-Json -Depth 8; [System.IO.File]::WriteAllText($p,$json,(New-Object System.Text.UTF8Encoding($false)))"
exit /b 0

:progress
setlocal EnableDelayedExpansion
set /a "filled=%1*20/%2"
set "bar="
for /l %%I in (1,1,20) do (
    if %%I LEQ !filled! (set "bar=!bar!#") else (set "bar=!bar!-")
)
echo.
echo [!bar!] Step %1/%2 - %~3
endlocal
exit /b 0

:fail
echo.
echo Setup failed. Fix the error above and run start_sparky.bat again.
pause >nul
exit /b 1
