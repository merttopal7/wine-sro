#!/bin/bash

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

show_menu() {
    clear
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}  Silkroad Online Server - Management Panel${NC}"
    echo -e "${GREEN}================================================${NC}"
    echo ""
    echo "1. 🚀 Install and Start (First-time Setup)"
    echo "2. ▶️  Start Containers"
    echo "3. ⏹️  Stop Containers"
    echo "4. 🔄 Restart Containers"
    echo "5. 📊 Status Check"
    echo "6. 📋 View Logs"
    echo "7. 🧪 Windows Features Check"
    echo "8. 💾 Create Backup"
    echo "9. 🗑️  Clean Install (Deletes all data!)"
    echo "10. 🌐 Open Web GUI"
    echo "11. 🗄️  Open CloudBeaver (Database Manager)"
    echo "0. ❌ Exit"
    echo ""
    echo -e "${CYAN}Docker Status:${NC}"
    docker ps --filter "name=sro-" --format "table {{.Names}}\t{{.Status}}" 2>/dev/null || echo "Container not running"
    echo ""
}

install_full() {
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}🚀 Full Installation Starting${NC}"
    echo -e "${GREEN}================================================${NC}"
    echo ""
    
    # Call install.sh script
    if [ -f "./install.sh" ]; then
        chmod +x ./install.sh
        ./install.sh
    else
        echo -e "${RED}❌ install.sh not found!${NC}"
        read -p "Press Enter to continue..."
    fi
}

start_containers() {
    echo -e "${GREEN}▶️  Starting containers...${NC}"
    docker-compose -f docker-compose-ready.yml up -d
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Containers started!${NC}"
        echo ""
        echo "Connection information:"
        echo "  - Web GUI:  http://localhost:6080//vnc.html"
        echo "  - VNC:      localhost:5900"
        echo "  - MSSQL:    localhost:1433"
    else
        echo -e "${RED}❌ Failed to start!${NC}"
    fi
    read -p "Press Enter to continue..."
}

stop_containers() {
    echo -e "${YELLOW}⏹️  Stopping containers...${NC}"
    docker-compose -f docker-compose-ready.yml down
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Containers stopped!${NC}"
    else
        echo -e "${RED}❌ Failed to stop!${NC}"
    fi
    read -p "Press Enter to continue..."
}

restart_containers() {
    echo -e "${BLUE}🔄 Restarting containers...${NC}"
    docker-compose -f docker-compose-ready.yml restart
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ Containers restarted!${NC}"
    else
        echo -e "${RED}❌ Failed to restart!${NC}"
    fi
    read -p "Press Enter to continue..."
}

check_status() {
    echo -e "${CYAN}================================================${NC}"
    echo -e "${CYAN}📊 Status Check${NC}"
    echo -e "${CYAN}================================================${NC}"
    echo ""
    
    echo "Container Status:"
    echo "-----------------"
    docker ps -a --filter "name=sro-" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
    
    echo ""
    echo ""
    echo "Port Status:"
    echo "------------"
    
    # MSSQL
    if netstat -tuln | grep -q ":1433 "; then
        echo -e "MSSQL (1433):  ${GREEN}✅ Open${NC}"
    else
        echo -e "MSSQL (1433):  ${RED}❌ Closed${NC}"
    fi
    
    # VNC
    if netstat -tuln | grep -q ":5900 "; then
        echo -e "VNC (5900):    ${GREEN}✅ Open${NC}"
    else
        echo -e "VNC (5900):    ${RED}❌ Closed${NC}"
    fi
    
    # Web GUI
    if netstat -tuln | grep -q ":6080 "; then
        echo -e "Web GUI (6080): ${GREEN}✅ Open${NC}"
    else
        echo -e "Web GUI (6080): ${RED}❌ Closed${NC}"
    fi
    
    echo ""
    echo ""
    echo "Disk Usage:"
    echo "-----------"
    docker system df
    
    echo ""
    read -p "Press Enter to continue..."
}

view_logs() {
    echo -e "${PURPLE}================================================${NC}"
    echo -e "${PURPLE}📋 Log Viewer${NC}"
    echo -e "${PURPLE}================================================${NC}"
    echo ""
    echo "1. SRO Server logs"
    echo "2. MSSQL logs"
    echo "3. Both (live)"
    echo "0. Back"
    echo ""
    read -p "Your choice: " log_choice
    
    case $log_choice in
        1)
            docker logs -f sro-server
            ;;
        2)
            docker logs -f sro-mssql
            ;;
        3)
            docker-compose -f docker-compose-ready.yml logs -f
            ;;
        0)
            return
            ;;
        *)
            echo -e "${RED}Invalid choice!${NC}"
            sleep 2
            ;;
    esac
}

check_features() {
    echo -e "${BLUE}================================================${NC}"
    echo -e "${BLUE}🧪 Windows Features Check${NC}"
    echo -e "${BLUE}================================================${NC}"
    echo ""
    
    docker exec -it sro-server /tmp/check-features.sh
    
    echo ""
    read -p "Press Enter to continue..."
}

backup_data() {
    echo -e "${YELLOW}================================================${NC}"
    echo -e "${YELLOW}💾 Backup Operation${NC}"
    echo -e "${YELLOW}================================================${NC}"
    echo ""
    
    timestamp=$(date +%Y-%m-%d_%H-%M-%S)
    backup_folder="backups/backup_${timestamp}"
    
    mkdir -p "$backup_folder"
    
    echo "Backup folder: $backup_folder"
    echo ""
    
    echo "Backing up MSSQL databases..."
    docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C \
        -Q "BACKUP DATABASE SRO_VT_SHARD TO DISK='/var/opt/mssql/backup/SRO_VT_SHARD.bak' WITH FORMAT;" 2>/dev/null
    docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C \
        -Q "BACKUP DATABASE SRO_VT_LOG TO DISK='/var/opt/mssql/backup/SRO_VT_LOG.bak' WITH FORMAT;" 2>/dev/null
    docker exec sro-mssql /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "Sro@Pass123456" -C \
        -Q "BACKUP DATABASE SRO_VT_ACCOUNT TO DISK='/var/opt/mssql/backup/SRO_VT_ACCOUNT.bak' WITH FORMAT;" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ MSSQL backup completed${NC}"
        
        # Copy backup files
        docker cp sro-mssql:/var/opt/mssql/backup/SRO_VT_SHARD.bak "$backup_folder/"
        docker cp sro-mssql:/var/opt/mssql/backup/SRO_VT_LOG.bak "$backup_folder/"
        docker cp sro-mssql:/var/opt/mssql/backup/SRO_VT_ACCOUNT.bak "$backup_folder/"
        
        echo -e "${GREEN}✅ Backup files copied${NC}"
    else
        echo -e "${RED}❌ MSSQL backup failed!${NC}"
    fi
    
    # Config files
    if [ -d "configs" ]; then
        echo ""
        echo "Copying config files..."
        cp -r configs "$backup_folder/"
        echo -e "${GREEN}✅ Config files copied${NC}"
    fi
    
    echo ""
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}Backup Complete!${NC}"
    echo -e "${GREEN}================================================${NC}"
    echo ""
    echo "Backup location: $backup_folder"
    echo ""
    echo "Contents:"
    ls -lh "$backup_folder"
    
    echo ""
    read -p "Press Enter to continue..."
}

clean_install() {
    echo -e "${RED}================================================${NC}"
    echo -e "${RED}⚠️  CLEAN INSTALL - ALL DATA WILL BE DELETED!${NC}"
    echo -e "${RED}================================================${NC}"
    echo ""
    echo -e "${YELLOW}This operation will:${NC}"
    echo "  - Delete all containers"
    echo "  - Delete all volumes"
    echo "  - Delete MSSQL databases"
    echo "  - Delete Wine settings"
    echo ""
    read -p "Are you sure? (yes/no): " confirm
    
    if [ "$confirm" = "yes" ]; then
        echo ""
        echo "Deleting containers and volumes..."
        docker-compose -f docker-compose-ready.yml down -v
        
        echo "Cleaning Docker images..."
        docker image prune -a -f
        
        echo -e "${GREEN}✅ Cleanup completed!${NC}"
        echo ""
        echo "For a new installation, use option '1. Install and Start' from the menu."
    else
        echo -e "${YELLOW}Operation cancelled.${NC}"
    fi
    
    echo ""
    read -p "Press Enter to continue..."
}

open_webgui() {
    echo -e "${CYAN}🌐 Opening Web GUI...${NC}"
    
    # Port check
    if netstat -tuln | grep -q ":6080 "; then
        # Linux uses xdg-open, MacOS uses open
        if command -v xdg-open &> /dev/null; then
            xdg-open http://localhost:6080//vnc.html &
        elif command -v open &> /dev/null; then
            open http://localhost:6080//vnc.html &
        else
            echo "Open in your browser: http://localhost:6080//vnc.html"
        fi
        echo -e "${GREEN}✅ Web GUI opened${NC}"
    else
        echo -e "${RED}❌ Web GUI is not running! (Port 6080 closed)${NC}"
        echo "Try starting the containers (Option 2)"
    fi
    
    sleep 2
}

open_cloudbeaver() {
    echo -e "${CYAN}🗄️  Opening CloudBeaver Database Manager...${NC}"
    
    # Port check
    if netstat -tuln | grep -q ":8978 "; then
        if command -v xdg-open &> /dev/null; then
            xdg-open http://localhost:8978 &
        elif command -v open &> /dev/null; then
            open http://localhost:8978 &
        else
            echo "Open in your browser: http://localhost:8978"
        fi
        echo -e "${GREEN}✅ CloudBeaver opened${NC}"
    else
        echo -e "${RED}❌ CloudBeaver is not running! (Port 8978 closed)${NC}"
        echo "Try starting the containers (Option 2)"
    fi
    
    sleep 2
}

# Main loop
while true; do
    show_menu
    read -p "Your choice (0-11): " choice
    
    case $choice in
        1) install_full ;;
        2) start_containers ;;
        3) stop_containers ;;
        4) restart_containers ;;
        5) check_status ;;
        6) view_logs ;;
        7) check_features ;;
        8) backup_data ;;
        9) clean_install ;;
        10) open_webgui ;;
        11) open_cloudbeaver ;;
        0)
            echo -e "${GREEN}Exiting...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice!${NC}"
            sleep 2
            ;;
    esac
done
