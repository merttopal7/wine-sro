@echo off
chcp 65001 >nul
title Silkroad Online Server - Management Panel

:menu
cls
COLOR 0A
echo ================================================
echo   Silkroad Online Server - Management Panel
echo ================================================
echo.
echo 1. Install and Start (First-time Setup)
echo 2. Start Containers
echo 3. Stop Containers
echo 4. Restart Containers
echo 5. Status Check
echo 6. View Logs
echo 7. Windows Features Check
echo 8. Create Backup
echo 9. Clean Install (Deletes all data!)
echo 10. Open Web GUI
echo 11. Open CloudBeaver (Database Manager)
echo 0. Exit
echo.
echo ------------------------------------------------
echo Docker Status:
docker ps --filter "name=sro-" --format "table {{.Names}}  {{.Status}}" 2>nul
echo ------------------------------------------------
echo.
set /p "choice=Your choice (0-11): "

if "%choice%"=="1" goto install
if "%choice%"=="2" goto start
if "%choice%"=="3" goto stop
if "%choice%"=="4" goto restart
if "%choice%"=="5" goto status
if "%choice%"=="6" goto logs
if "%choice%"=="7" goto features
if "%choice%"=="8" goto backup
if "%choice%"=="9" goto clean
if "%choice%"=="10" goto webgui
if "%choice%"=="11" goto cloudbeaver
if "%choice%"=="0" goto exit

echo.
echo Invalid choice!
timeout /t 2 /nobreak >nul
goto menu

:install
cls
call install.bat
pause
goto menu

:start
cls
COLOR 0A
echo Starting containers...
echo.
docker compose -f docker-compose-ready.yml up -d
if %ERRORLEVEL% EQU 0 (
    echo.
    echo [OK] Containers started!
    echo.
    echo Connection information:
    echo   - Web GUI:  http://localhost:6080
    echo   - VNC:      localhost:5900
    echo   - MSSQL:    localhost:1433
) else (
    echo.
    echo [ERROR] Failed to start containers!
)
pause
goto menu

:stop
cls
COLOR 0C
echo Stopping containers...
echo.
docker compose -f docker-compose-ready.yml down
if %ERRORLEVEL% EQU 0 (
    echo.
    echo [OK] Containers stopped!
) else (
    echo.
    echo [ERROR] Failed to stop containers!
)
pause
goto menu

:restart
cls
COLOR 0E
echo Restarting containers...
echo.
docker compose -f docker-compose-ready.yml restart
if %ERRORLEVEL% EQU 0 (
    echo.
    echo [OK] Containers restarted!
) else (
    echo.
    echo [ERROR] Failed to restart containers!
)
pause
goto menu

:status
cls
call status.bat
goto menu

:logs
cls
call logs.bat
goto menu

:features
cls
COLOR 0B
echo Checking Windows Features...
echo.
docker exec -it sro-server /tmp/check-features.sh
echo.
pause
goto menu

:backup
cls
call backup.bat
goto menu

:clean
cls
COLOR 0C
echo ================================================
echo CLEAN INSTALL - ALL DATA WILL BE DELETED!
echo ================================================
echo.
echo This operation will:
echo   - Delete all containers
echo   - Delete all volumes
echo   - Delete MSSQL databases
echo   - Delete Wine settings
echo.
set /p "confirm=Are you sure? (Type YES): "

if /i "%confirm%"=="YES" (
    echo.
    echo Deleting containers and volumes...
    docker compose -f docker-compose-ready.yml down -v
    
    echo Cleaning Docker images...
    docker image prune -a -f
    
    echo.
    echo [OK] Cleanup completed!
    echo.
    echo For a new installation, use option '1. Install and Start' from the menu.
) else (
    echo.
    echo Operation cancelled.
)
pause
goto menu

:webgui
cls
COLOR 0B
echo Opening Web GUI...
echo.

REM Port check
netstat -an | findstr ":6080" >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    start http://localhost:6080//vnc.html
    echo [OK] Web GUI opened
    timeout /t 2 /nobreak >nul
) else (
    echo [ERROR] Web GUI is not running! (Port 6080 closed)
    echo Try starting the containers (Option 2)
    pause
)
goto menu

:cloudbeaver
cls
COLOR 0B
echo Opening CloudBeaver Database Manager...
echo.

REM Port check
netstat -an | findstr ":8978" >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    start http://localhost:8978
    echo [OK] CloudBeaver opened
    timeout /t 2 /nobreak >nul
) else (
    echo [ERROR] CloudBeaver is not running! (Port 8978 closed)
    echo Try starting the containers (Option 2)
    pause
)
goto menu

:exit
cls
echo.
echo Exiting...
timeout /t 1 /nobreak >nul
exit /b
