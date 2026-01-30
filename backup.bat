@echo off
chcp 65001 >nul
COLOR 0D

echo ================================================
echo Silkroad Online Server - Backup
echo ================================================
echo.

REM Get date (robust method)
for /f "usebackq tokens=1-3 delims=. " %%a in (`powershell Get-Date -Format "yyyy.MM.dd.HH.mm.ss"`) do set "datestamp=%%a"
if "%datestamp%"=="" (
    for /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
    set "YYYY=%dt:~0,4%" & set "MM=%dt:~4,2%" & set "DD=%dt:~6,2%"
    set "HH=%dt:~8,2%" & set "Min=%dt:~10,2%" & set "Sec=%dt:~12,2%"
    set "datestamp=%YYYY%-%MM%-%DD%_%HH%-%Min%-%Sec%"
)

set "backup_folder=backups\backup_%datestamp%"

echo Backup folder: %backup_folder%
echo.

REM Create backup folder
if not exist "backups" mkdir backups
if not exist "%backup_folder%" mkdir "%backup_folder%"

echo Backing up MSSQL databases...
docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C -Q "BACKUP DATABASE SRO_VT_SHARD TO DISK='/var/opt/mssql/backup/SRO_VT_SHARD.bak' WITH FORMAT;" 2>nul
docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C -Q "BACKUP DATABASE SRO_VT_LOG TO DISK='/var/opt/mssql/backup/SRO_VT_LOG.bak' WITH FORMAT;" 2>nul
docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C -Q "BACKUP DATABASE SRO_VT_ACCOUNT TO DISK='/var/opt/mssql/backup/SRO_VT_ACCOUNT.bak' WITH FORMAT;" 2>nul

if %ERRORLEVEL% EQU 0 (
    echo [OK] MSSQL backup completed
    
    REM Copy backup files
    docker cp sro-mssql:/var/opt/mssql/backup/SRO_VT_SHARD.bak "%backup_folder%\"
    docker cp sro-mssql:/var/opt/mssql/backup/SRO_VT_LOG.bak "%backup_folder%\"
    docker cp sro-mssql:/var/opt/mssql/backup/SRO_VT_ACCOUNT.bak "%backup_folder%\"
    
    echo [OK] Backup files copied
) else (
    echo [ERROR] MSSQL backup failed!
)

echo.
echo Copying config files...
if exist "configs" (
    xcopy "configs\*" "%backup_folder%\configs\" /E /I /Y >nul
    echo [OK] Config files copied
)

echo.
echo ================================================
echo Backup Complete!
echo ================================================
echo.
echo Backup location: %backup_folder%
echo.
echo Contents:
dir /B "%backup_folder%"

echo.
pause
