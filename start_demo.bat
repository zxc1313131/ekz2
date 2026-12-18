@echo off
setlocal
cd /d "%~dp0"

tasklist /FI "IMAGENAME eq vcxsrv.exe" 2>nul | find /I "vcxsrv.exe" >nul
if errorlevel 1 (
    start "" "C:\Program Files\VcXsrv\xlaunch.exe" -run "%~dp0config.xlaunch"
    timeout /t 2 /nobreak >nul
)

docker compose up -d --build
if errorlevel 1 (
    echo Failed to start Docker Compose services.
    pause
    exit /b 1
)

docker compose top app 2>nul | findstr /C:"demo.py" >nul
if not errorlevel 1 (
    echo demo.py is already running in the notes_app container.
    pause
    exit /b 0
)

docker compose exec -d app sh -c "exec python demo.py > /tmp/demo.log 2>&1"
echo demo.py started in the notes_app container. The window is displayed through XLaunch.
pause
