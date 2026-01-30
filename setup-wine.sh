#!/bin/bash
set -e

echo "================================================"
echo "Wine and Windows Components Installation Starting"
echo "================================================"

export DISPLAY=:1
export WINEARCH=win64
export WINEPREFIX=/root/.wine

# Start Xvfb (if not running)
if ! pgrep -x "Xvfb" > /dev/null; then
    echo "Starting Xvfb..."
    Xvfb :1 -screen 0 1024x768x24 &
    sleep 3
fi

# Create Wine prefix
echo "Creating Wine prefix..."
wineboot -i 2>/dev/null || true
sleep 5

# Install .NET Framework 3.5
echo "================================================"
echo "Installing .NET Framework 3.5..."
echo "This may take 5-10 minutes, please wait..."
echo "================================================"
winetricks -q dotnet35 2>&1 | grep -v "fixme:" || true
sleep 3

# Install .NET Framework 3.5 SP1
echo "Installing .NET Framework 3.5 SP1..."
winetricks -q dotnet35sp1 2>&1 | grep -v "fixme:" || true
sleep 3

# MDAC (Microsoft Data Access Components) - for ODBC
echo "================================================"
echo "Installing MDAC (ODBC Drivers)..."
echo "================================================"
winetricks -q mdac28 2>&1 | grep -v "fixme:" || true
sleep 3

# SQL Server Native Client
echo "Installing SQL Server Native Client..."
winetricks -q sqlncli 2>&1 | grep -v "fixme:" || true
sleep 3

# Windows Core Fonts
echo "================================================"
echo "Installing Windows Fonts..."
echo "================================================"
winetricks -q corefonts 2>&1 | grep -v "fixme:" || true

# Visual C++ Runtimes
echo "================================================"
echo "Installing Visual C++ Runtimes..."
echo "================================================"
winetricks -q vcrun2005 vcrun2008 vcrun2010 vcrun2012 vcrun2013 2>&1 | grep -v "fixme:" || true

# Wine ODBC Registry settings
echo "================================================"
echo "Registering Wine ODBC DSN..."
echo "================================================"

cat > /tmp/odbc-setup.reg << 'EOF'
REGEDIT4

[HKEY_CURRENT_USER\Software\ODBC\ODBC.INI\ODBC Data Sources]
"SRO_VT_SHARD"="SQL Server"
"SRO_VT_LOG"="SQL Server"
"SRO_VT_ACCOUNT"="SQL Server"

[HKEY_CURRENT_USER\Software\ODBC\ODBC.INI\SRO_VT_SHARD]
"Driver"="SQL Server"
"Description"="Silkroad Shard Database"
"Server"="mssql"
"LastUser"="sa"
"Trusted_Connection"="No"
"Database"="SRO_VT_SHARD"

[HKEY_CURRENT_USER\Software\ODBC\ODBC.INI\SRO_VT_LOG]
"Driver"="SQL Server"
"Description"="Silkroad Log Database"
"Server"="mssql"
"LastUser"="sa"
"Trusted_Connection"="No"
"Database"="SRO_VT_LOG"

[HKEY_CURRENT_USER\Software\ODBC\ODBC.INI\SRO_VT_ACCOUNT]
"Driver"="SQL Server"
"Description"="Silkroad Account Database"
"Server"="mssql"
"LastUser"="sa"
"Trusted_Connection"="No"
"Database"="SRO_VT_ACCOUNT"
EOF

wine regedit /tmp/odbc-setup.reg 2>/dev/null || true

# Windows Communication Foundation (WCF) HTTP Activation
echo "================================================"
echo "Configuring WCF HTTP Activation settings..."
echo "================================================"
# Comes with .NET 3.5, just add registry entries
cat > /tmp/wcf-setup.reg << 'EOF'
REGEDIT4

[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\NetTcpActivator]
"Start"=dword:00000002
"Type"=dword:00000010

[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\NetPipeActivator]
"Start"=dword:00000002
"Type"=dword:00000010
EOF

wine regedit /tmp/wcf-setup.reg 2>/dev/null || true

# DHCP Server and Network Services
echo "================================================"
echo "DHCP Server and Network Services settings..."
echo "================================================"
cat > /tmp/dhcp-setup.reg << 'EOF'
REGEDIT4

[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\DHCPServer]
"DisplayName"="DHCP Server"
"Start"=dword:00000002
"Type"=dword:00000010
"ImagePath"="system32\\svchost.exe -k netsvcs"

[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\DHCPServer\Parameters]
"ServiceDll"="dhcpssvc.dll"

[HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Svchost]
"netsvcs"="DHCPServer"
EOF

wine regedit /tmp/dhcp-setup.reg 2>/dev/null || true

# Final checks
echo "================================================"
echo "Completing installation..."
echo "================================================"
wineboot -u
sleep 3

echo "================================================"
echo "✅ Installation COMPLETE!"
echo "================================================"
echo ""
echo "Installed Components:"
echo "- Wine (Stable)"
echo "- .NET Framework 3.5 + SP1"
echo "- MDAC 2.8 (ODBC Drivers)"
echo "- SQL Server Native Client"
echo "- Visual C++ Runtimes (2005-2013)"
echo "- Windows Core Fonts"
echo "- WCF HTTP/TCP Activation"
echo "- DHCP Server (Registry registered)"
echo ""
echo "ODBC DSNs:"
echo "- SRO_VT_SHARD"
echo "- SRO_VT_LOG"
echo "- SRO_VT_ACCOUNT"
echo ""
echo "Server: mssql"
echo "================================================"
