# Silkroad Online Server - Docker Setup

A Docker-based setup for running Silkroad Online private server on Linux using Wine, with MSSQL database support.

## Overview

This project provides a containerized environment to run Silkroad Online server executables (originally Windows-based) on Linux using:

- **Wine** - Windows compatibility layer for running .exe files
- **MSSQL Server 2019** - Database server for game data
- **noVNC** - Web-based VNC for GUI access
- **Docker Compose** - Container orchestration

## Prerequisites

- **Docker Desktop** (Windows/Mac) or **Docker Engine** (Linux)
- **Docker Compose** (included with Docker Desktop)
- Silkroad Online server files (executables and DLLs)

## Directory Structure

```
wine-sro/
├── SilkroadServer/     # Your Silkroad server files go here
│   ├── GatewayServer.exe
│   ├── AgentServer.exe
│   ├── DownloadServer.exe
│   ├── FarmServer.exe
│   └── *.dll files
├── configs/            # Configuration files
├── db-init/            # Database initialization scripts
├── backups/            # Backup files (auto-created)
├── docker-compose-ready.yml
├── Dockerfile-complete
└── *.bat / *.sh        # Management scripts
```

## Quick Start

### Windows

1. Copy your Silkroad server files to `SilkroadServer/` folder
2. Run `manage.bat`
3. Select option **1** for first-time installation
4. Wait for installation to complete (15-20 minutes on first run)
5. Access Web GUI at http://localhost:6080

### Linux/macOS

```bash
chmod +x *.sh
./manage.sh
```

## Management Commands

| Script | Description |
|--------|-------------|
| `manage.bat` / `manage.sh` | Main management menu |
| `install.bat` / `install.sh` | First-time installation |
| `backup.bat` | Create database backup |
| `status.bat` | Check container status |
| `logs.bat` | View container logs |
| `restart.bat` | Restart containers |
| `stop.bat` | Stop containers |

## Connection Information

| Service | Address | Credentials |
|---------|---------|-------------|
| **Web GUI (noVNC)** | http://localhost:6080 | - |
| **VNC** | localhost:5900 | Password: `wine` |
| **MSSQL** | localhost:1433 | User: `sa`, Password: `Sro@Pass123456` |

### Game Server Ports

| Port | Service |
|------|---------|
| 15779 | Gateway Server |
| 15882 | Agent Server |
| 15884 | Download Server |
| 15885 | Farm Server |

## Starting the Game Server

1. Open Web GUI at http://localhost:6080
2. Open a terminal in the VNC window
3. Run the following commands:

```bash
cd /root/SilkroadServer
wine GatewayServer.exe
```

## ODBC Configuration

The following ODBC DSNs are pre-configured:

- `SRO_VT_SHARD` - Main game database
- `SRO_VT_LOG` - Log database  
- `SRO_VT_ACCOUNT` - Account database

All DSNs connect to the `mssql` container on port 1433.

## Installed Components

- Wine (Stable)
- .NET Framework 3.5 + SP1
- MDAC 2.8 (ODBC Drivers)
- SQL Server Native Client
- Visual C++ Runtimes (2005-2013)
- Windows Core Fonts
- WCF HTTP/TCP Activation

## Troubleshooting

### MSSQL shows "unhealthy" status

The sqlcmd tool path may be incorrect. Ensure `docker-compose-ready.yml` uses:
```yaml
test: /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C -Q "SELECT 1" || exit 1
```

### Containers won't start after volume removal

Run a clean install:
```bash
docker compose -f docker-compose-ready.yml down -v
docker compose -f docker-compose-ready.yml up -d
```

### Wine applications crash

Check Windows Features status:
```bash
docker exec -it sro-server /tmp/check-features.sh
```

## Backup & Restore

### Create Backup
Run `backup.bat` or use option 8 in the management menu.

Backups are saved to `backups/backup_<timestamp>/` and include:
- MSSQL database backups (.bak files)
- Configuration files

### Restore Backup
1. Stop containers
2. Copy .bak files to MSSQL container
3. Use SSMS or sqlcmd to restore databases

## Clean Install

To completely reset and start fresh:

1. Run `manage.bat` and select option **9** (Clean Install)
2. Type `YES` to confirm
3. Run option **1** for fresh installation

**Warning:** This deletes all data including databases!

## License

This Docker setup is provided as-is for educational purposes.
