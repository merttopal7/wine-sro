@echo off
chcp 65001 >nul
COLOR 0C

echo ================================================
echo Silkroad Online Server - Stop
echo ================================================
echo.

docker compose -f docker-compose-ready.yml down

if %ERRORLEVEL% EQU 0 (
    echo.
    echo [OK] Containers stopped!
) else (
    echo.
    echo [ERROR] Failed to stop containers!
)

echo.
pause
