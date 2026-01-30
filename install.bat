@echo off
chcp 65001 >nul
COLOR 0A

echo ================================================
echo Silkroad Online Server - Windows Installation
echo ================================================
echo.

REM Docker check
where docker >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Docker is not installed!
    echo Download Docker Desktop: https://www.docker.com/products/docker-desktop
    pause
    exit /b 1
)

where docker compose >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Docker Compose is not installed!
    echo It comes with Docker Desktop.
    pause
    exit /b 1
)

echo [OK] Docker is installed
echo.

REM Create folder structure
echo Creating folder structure...
if not exist "SilkroadServer" mkdir SilkroadServer
if not exist "configs" mkdir configs
if not exist "db-init" mkdir db-init
if not exist "wine_prefix" mkdir wine_prefix

REM Silkroad files check
dir /b "SilkroadServer\*" >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [WARNING] SilkroadServer folder is empty!
    echo Copy your Silkroad server files to SilkroadServer\ folder:
    echo   - GatewayServer.exe
    echo   - AgentServer.exe
    echo   - DownloadServer.exe
    echo   - FarmServer.exe
    echo   - DLL files
    echo.
    set /p "continue=Do you want to continue? (Y/N): "
    if /i not "%continue%"=="Y" exit /b 1
)

echo.
echo ================================================
echo Starting Docker Containers
echo ================================================
echo.
echo This may take 15-20 minutes on first run:
echo   1. Docker image build (5 min)
echo   2. MSSQL startup (1 min)
echo   3. Wine + .NET 3.5 installation (10-15 min)
echo.
pause

REM Clean old containers
echo.
echo Cleaning old containers...
docker compose -f docker-compose-ready.yml down -v 2>nul

REM Build and start
echo.
echo Building Docker image...
docker compose -f docker-compose-ready.yml build
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Build failed!
    pause
    exit /b 1
)

echo.
echo Starting containers...
docker compose -f docker-compose-ready.yml up -d
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Failed to start containers!
    pause
    exit /b 1
)

echo.
echo ================================================
echo Monitoring Installation Progress
echo ================================================
echo.
echo MSSQL is starting...
echo Waiting

REM Wait for MSSQL to be ready
:wait_mssql
docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C -Q "SELECT 1" >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo | set /p="."
    timeout /t 2 /nobreak >nul
    goto wait_mssql
)

echo.
echo [OK] MSSQL is ready!
echo.
echo Starting Wine and .NET installation...
echo This may take 10-15 minutes, please wait...
echo.

REM Show Wine setup logs (optional)
start /min docker logs -f sro-server

REM Wait until setup is complete
:wait_setup
docker exec sro-server test -f /root/.wine/.setup_complete 2>nul
if %ERRORLEVEL% NEQ 0 (
    timeout /t 5 /nobreak >nul
    goto wait_setup
)

echo.
echo ================================================
echo INSTALLATION COMPLETE!
echo ================================================
echo.
echo Connection Information:
echo   - Web GUI:  http://localhost:6080
echo   - VNC:      localhost:5900 (password: wine)
echo   - MSSQL:    localhost:1433 (sa / Sro@Pass123456)
echo.
echo Container Files:
echo   - /root/SilkroadServer/ (Windows applications)
echo   - /root/configs/ (Config files)
echo.
echo To Start the Server:
echo   1. Open http://localhost:6080
echo   2. Open a terminal
echo   3. Run commands:
echo      cd /root/SilkroadServer
echo      wine GatewayServer.exe
echo.
echo Useful Commands:
echo   - View logs:    docker logs -f sro-server
echo   - Stop:         stop.bat
echo   - Restart:      restart.bat
echo.
echo Opening Web GUI automatically...
timeout /t 3 /nobreak >nul
start http://localhost:6080

echo.
echo ================================================
pause
