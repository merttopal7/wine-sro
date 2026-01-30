@echo off
chcp 65001 >nul
COLOR 0E

echo ================================================
echo Silkroad Online Server - Restart
echo ================================================
echo.

docker compose -f docker-compose-ready.yml restart

if %ERRORLEVEL% EQU 0 (
    echo.
    echo [OK] Containers restarted!
    echo.
    echo Web GUI: http://localhost:6080
    echo.
    timeout /t 3 /nobreak >nul
    start http://localhost:6080
) else (
    echo.
    echo [ERROR] Failed to restart containers!
)

echo.
pause
