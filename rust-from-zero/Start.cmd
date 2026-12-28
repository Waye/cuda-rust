@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "PATH=%USERPROFILE%\.cargo\bin;%PATH%"
set "PYTHONUTF8=1"
if exist index.html start "" "index.html"
py -3 -V >nul 2>&1
if not errorlevel 1 (
    py -3 learn
) else (
    python -V >nul 2>&1
    if errorlevel 1 (
        echo Please install Python 3.9 or newer. See README.md.
    ) else (
        python learn
    )
)
pause
