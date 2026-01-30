#!/bin/bash
set -e

echo "================================================"
echo "Silkroad Online Server - Docker Container"
echo "================================================"

# Wine setup check
if [ ! -f "/root/.wine/.setup_complete" ]; then
    echo "⚙️  First run detected"
    echo "Installing Wine and Windows Components..."
    echo "This may take 10-15 minutes"
    echo "================================================"
    
    # Start Xvfb
    Xvfb :1 -screen 0 1024x768x24 &
    sleep 3
    
    # Wine setup
    /tmp/setup-wine.sh
    
    # Mark setup as complete
    touch /root/.wine/.setup_complete
    
    echo "================================================"
    echo "✅ Initial setup complete!"
    echo "Restarting container..."
    echo "================================================"
else
    echo "✅ Wine is already installed"
fi

# Start Supervisor
echo "Starting services..."
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf
