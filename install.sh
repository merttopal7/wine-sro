#!/bin/bash

echo "================================================"
echo "Silkroad Online Server - Automatic Installation"
echo "================================================"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Folder check
echo "📁 Checking folder structure..."
mkdir -p SilkroadServer configs db-init wine_prefix

# Docker check
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed!${NC}"
    echo "To install Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose is not installed!${NC}"
    echo "To install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

echo -e "${GREEN}✅ Docker is installed${NC}"
echo ""

# Silkroad files check
if [ -z "$(ls -A SilkroadServer)" ]; then
    echo -e "${YELLOW}⚠️  SilkroadServer folder is empty!${NC}"
    echo "Copy your Silkroad server files to SilkroadServer/ folder:"
    echo "  - GatewayServer.exe"
    echo "  - AgentServer.exe"
    echo "  - DownloadServer.exe"
    echo "  - FarmServer.exe"
    echo "  - DLL files"
    echo ""
    read -p "Do you want to continue? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""
echo "================================================"
echo "🚀 Starting Docker Containers"
echo "================================================"
echo ""
echo "This may take 15-20 minutes on first run:"
echo "  1. Docker image build (5 min)"
echo "  2. MSSQL startup (1 min)"
echo "  3. Wine + .NET 3.5 installation (10-15 min)"
echo ""

# Clean old containers
echo "🧹 Cleaning old containers..."
docker-compose -f docker-compose-ready.yml down -v 2>/dev/null || true

# Build and start
echo ""
echo "🔨 Building Docker image..."
docker-compose -f docker-compose-ready.yml build

echo ""
echo "▶️  Starting containers..."
docker-compose -f docker-compose-ready.yml up -d

echo ""
echo "================================================"
echo "📊 Monitoring Installation Progress"
echo "================================================"
echo ""
echo "MSSQL is starting..."
echo -n "Waiting"

# Wait for MSSQL to be ready
until docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C -Q "SELECT 1" &>/dev/null; do
    echo -n "."
    sleep 2
done
echo ""
echo -e "${GREEN}✅ MSSQL is ready!${NC}"

echo ""
echo "Starting Wine and .NET installation..."
echo "This may take 10-15 minutes, please wait..."
echo ""

# Watch Wine setup logs
docker logs -f sro-server &
LOG_PID=$!

# Wait until setup is complete
while ! docker exec sro-server test -f /root/.wine/.setup_complete 2>/dev/null; do
    sleep 5
done

# Stop log watching
kill $LOG_PID 2>/dev/null || true

echo ""
echo "================================================"
echo "✅ INSTALLATION COMPLETE!"
echo "================================================"
echo ""
echo "🌐 Connection Information:"
echo "  - Web GUI:  http://localhost:6080"
echo "  - VNC:      localhost:5900 (password: wine)"
echo "  - MSSQL:    localhost:1433 (sa / Sro@Pass123456)"
echo ""
echo "📂 Container Files:"
echo "  - /root/SilkroadServer/ (Windows applications)"
echo "  - /root/configs/ (Config files)"
echo ""
echo "🎮 To Start the Server:"
echo "  1. Open http://localhost:6080"
echo "  2. Open a terminal"
echo "  3. Run commands:"
echo "     cd /root/SilkroadServer"
echo "     wine GatewayServer.exe"
echo ""
echo "🔧 Useful Commands:"
echo "  - Container logs: docker logs -f sro-server"
echo "  - MSSQL logs:     docker logs -f sro-mssql"
echo "  - Stop:           docker-compose -f docker-compose-ready.yml down"
echo "  - Restart:        docker-compose -f docker-compose-ready.yml restart"
echo ""
echo "================================================"
