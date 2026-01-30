#!/bin/bash

# Wine Windows Features Check Script

echo "================================================"
echo "Windows Features Check"
echo "================================================"
echo ""

export DISPLAY=:1
export WINEARCH=win64
export WINEPREFIX=/root/.wine

echo "📋 Installed Windows Features:"
echo ""

# .NET Framework check
echo -n "✓ .NET Framework 3.5: "
if wine reg query "HKLM\\SOFTWARE\\Microsoft\\NET Framework Setup\\NDP\\v3.5" &>/dev/null; then
    echo "✅ INSTALLED"
else
    echo "❌ NOT INSTALLED"
fi

# ODBC Driver check
echo -n "✓ SQL Server ODBC Driver: "
if wine odbcad32 /Q &>/dev/null && wine reg query "HKCU\\Software\\ODBC\\ODBC.INI\\SRO_VT_SHARD" &>/dev/null; then
    echo "✅ INSTALLED"
else
    echo "❌ NOT INSTALLED"
fi

# WCF check
echo -n "✓ WCF HTTP Activation: "
if wine reg query "HKLM\\SYSTEM\\CurrentControlSet\\Services\\NetTcpActivator" &>/dev/null; then
    echo "✅ INSTALLED"
else
    echo "❌ NOT INSTALLED"
fi

# DHCP Server check
echo -n "✓ DHCP Server: "
if wine reg query "HKLM\\SYSTEM\\CurrentControlSet\\Services\\DHCPServer" &>/dev/null; then
    echo "✅ INSTALLED (Registry)"
else
    echo "❌ NOT INSTALLED"
fi

# MDAC check
echo -n "✓ MDAC (Microsoft Data Access): "
if wine reg query "HKLM\\SOFTWARE\\Microsoft\\DataAccess" &>/dev/null; then
    echo "✅ INSTALLED"
else
    echo "❌ NOT INSTALLED"
fi

# Visual C++ Runtimes
echo -n "✓ Visual C++ Runtimes: "
if ls $WINEPREFIX/drive_c/windows/system32/msvcp*.dll &>/dev/null; then
    echo "✅ INSTALLED"
else
    echo "❌ NOT INSTALLED"
fi

echo ""
echo "================================================"
echo "📊 ODBC Data Sources:"
echo "================================================"

wine odbcad32 /Q &>/dev/null
wine reg query "HKCU\\Software\\ODBC\\ODBC.INI\\ODBC Data Sources" 2>/dev/null | grep -E "SRO_VT" || echo "No ODBC DSN found"

echo ""
echo "================================================"
echo "🔍 Service Status:"
echo "================================================"

# WCF Services
echo "WCF Services:"
wine reg query "HKLM\\SYSTEM\\CurrentControlSet\\Services\\NetTcpActivator" /v Start 2>/dev/null | grep "Start" || echo "  NetTcpActivator: No registry entry"
wine reg query "HKLM\\SYSTEM\\CurrentControlSet\\Services\\NetPipeActivator" /v Start 2>/dev/null | grep "Start" || echo "  NetPipeActivator: No registry entry"

# DHCP Server
echo "DHCP Server:"
wine reg query "HKLM\\SYSTEM\\CurrentControlSet\\Services\\DHCPServer" /v Start 2>/dev/null | grep "Start" || echo "  DHCP Server: No registry entry"

echo ""
echo "================================================"
echo "✅ Check Complete"
echo "================================================"
