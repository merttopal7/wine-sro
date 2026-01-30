@echo off
chcp 65001 >nul
COLOR 0A

echo ================================================
echo Silkroad Online Server - Status Check
echo ================================================
echo.

echo Container Status:
echo -----------------
docker ps -a --filter "name=sro-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo.
echo.
echo Connection Test:
echo ----------------

REM MSSQL test
echo MSSQL (1433): 
netstat -an | findstr ":1433" >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] Port open
) else (
    echo [ERROR] Port closed
)

REM VNC test
echo VNC (5900): 
netstat -an | findstr ":5900" >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] Port open
) else (
    echo [ERROR] Port closed
)

REM Web GUI test
echo Web GUI (6080): 
netstat -an | findstr ":6080" >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] Port open
) else (
    echo [ERROR] Port closed
)

echo.
echo.
echo Windows Features Status:
echo ------------------------
docker exec sro-server /tmp/check-features.sh 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Container is not running!
)

echo.
echo.
echo Disk Usage:
echo -----------
docker system df

echo.
pause
