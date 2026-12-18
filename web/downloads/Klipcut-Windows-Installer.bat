@echo off
title Klipcut Windows Installer
color 0A
echo ============================================
echo   Klipcut Local Installer for Windows
echo ============================================
echo.

where winget >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] winget not found. Please install Python 3.12, Git, and FFmpeg manually.
    pause
    exit /b 1
)

echo [1/4] Checking Git, Python 3.12, and FFmpeg...
where git >nul 2>&1 || winget install --id Git.Git --accept-source-agreements --accept-package-agreements
where ffmpeg >nul 2>&1 || winget install --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements
py -3.12 --version >nul 2>&1 || winget install --id Python.Python.3.12 --scope user --accept-source-agreements --accept-package-agreements

echo.
echo [2/4] Downloading Klipcut to %USERPROFILE%\Klipcut ...
cd /d "%USERPROFILE%"
if not exist Klipcut (
    git clone https://github.com/shivrajkumar3699-oss/Klipcut.git Klipcut
) else (
    cd Klipcut
    git pull
    cd /d "%USERPROFILE%"
)

cd /d "%USERPROFILE%\Klipcut"
echo.
echo [3/4] Setting up Python virtual environment...
if not exist .venv (
    py -3.12 -m venv .venv 2>nul || python -m venv .venv
)
call .venv\Scripts\activate.bat
python -m pip install --upgrade pip
pip install -r requirements.txt

echo.
echo [4/4] Creating 1-click launcher start-klipcut.bat ...
(
echo @echo off
echo title Klipcut Server
echo cd /d "%%~dp0"
echo call .venv\Scripts\activate.bat
echo start "" http://127.0.0.1:8765
echo python -m studio.server
echo pause
) > start-klipcut.bat

echo.
echo Done! Launching Klipcut at http://127.0.0.1:8765 ...
start "" http://127.0.0.1:8765
python -m studio.server
pause
