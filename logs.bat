@echo off
chcp 65001 >nul
COLOR 0B

echo ================================================
echo Silkroad Online Server - Log Viewer
echo ================================================
echo.
echo 1. SRO Server logs
echo 2. MSSQL logs
echo 3. Both (live)
echo 4. Windows Features check
echo.
set /p "choice=Your choice (1-4): "

if "%choice%"=="1" (
    echo.
    echo Showing SRO Server logs...
    docker logs -f sro-server
)

if "%choice%"=="2" (
    echo.
    echo Showing MSSQL logs...
    docker logs -f sro-mssql
)

if "%choice%"=="3" (
    echo.
    echo Showing all logs...
    docker compose -f docker-compose-ready.yml logs -f
)

if "%choice%"=="4" (
    echo.
    echo Checking Windows Features...
    docker exec -it sro-server /tmp/check-features.sh
    echo.
    pause
)
