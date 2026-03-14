#!/bin/bash
# Example: Port forwarding from Mac Mini to MacBook
# Usage: bash port-forward-example.sh [service]

SERVER="macmini"  # Change to your server name from SSH config
SERVICE=${1:-help}

case $SERVICE in
    ollama)
        echo "Forwarding Ollama (port 11434)..."
        echo "Access at: http://localhost:11434"
        echo ""
        echo "Test with:"
        echo "  curl http://localhost:11434/api/tags"
        echo "  ollama list"
        echo ""
        echo "Press Ctrl+C to stop forwarding"
        ssh -L 11434:localhost:11434 -N $SERVER
        ;;
    
    jupyter)
        echo "Forwarding Jupyter Lab (port 8888)..."
        echo "Access at: http://localhost:8888"
        echo ""
        echo "This will also start Jupyter on the server"
        echo "Press Ctrl+C to stop"
        ssh -L 8888:localhost:8888 $SERVER "cd ~/projects && jupyter lab --no-browser"
        ;;
    
    postgres)
        echo "Forwarding PostgreSQL (port 5432)..."
        echo "Connect with: postgresql://localhost:5432"
        echo ""
        echo "Press Ctrl+C to stop forwarding"
        ssh -L 5432:localhost:5432 -N $SERVER
        ;;
    
    mysql)
        echo "Forwarding MySQL (port 3306)..."
        echo "Connect with: mysql://localhost:3306"
        echo ""
        echo "Press Ctrl+C to stop forwarding"
        ssh -L 3306:localhost:3306 -N $SERVER
        ;;
    
    web)
        echo "Forwarding web server (port 8000 -> 8000)..."
        echo "Access at: http://localhost:8000"
        echo ""
        echo "Press Ctrl+C to stop forwarding"
        ssh -L 8000:localhost:8000 -N $SERVER
        ;;
    
    background)
        echo "Starting port forward in background..."
        echo ""
        echo "Forwarding Ollama (11434) in background"
        ssh -L 11434:localhost:11434 -N -f $SERVER
        
        echo "Forwarding Jupyter (8888) in background"
        ssh -L 8888:localhost:8888 -N -f $SERVER
        
        echo ""
        echo "Tunnels started in background"
        echo ""
        echo "To stop background tunnels:"
        echo "  ps aux | grep 'ssh -L'"
        echo "  kill [PID]"
        ;;
    
    stop)
        echo "Stopping background SSH tunnels..."
        pkill -f "ssh -L.*$SERVER"
        echo "Tunnels stopped"
        ;;
    
    list)
        echo "Active SSH port forwards:"
        ps aux | grep "ssh -L" | grep -v grep
        ;;
    
    help|*)
        cat << 'EOF'
Port Forwarding Examples
========================

Usage: bash port-forward-example.sh [service]

Available services:
  ollama      - Forward Ollama AI (port 11434)
  jupyter     - Forward Jupyter Lab (port 8888)
  postgres    - Forward PostgreSQL (port 5432)
  mysql       - Forward MySQL (port 3306)
  web         - Forward web server (port 8000)
  background  - Start multiple tunnels in background
  stop        - Stop all background tunnels
  list        - List active tunnels

Manual port forwarding:
  ssh -L [local_port]:[remote_host]:[remote_port] server

Examples:
  # Forward single port
  ssh -L 8080:localhost:8080 -N macmini

  # Forward multiple ports
  ssh -L 8080:localhost:8080 -L 3306:localhost:3306 -N macmini

  # Forward in background (-f flag)
  ssh -L 8080:localhost:8080 -N -f macmini

  # Forward to different remote host through server
  ssh -L 5432:database.internal:5432 -N macmini

  # Dynamic port forwarding (SOCKS proxy)
  ssh -D 8080 -N macmini

Common flags:
  -L  Local port forward
  -N  No remote command (just forward)
  -f  Background mode
  -D  Dynamic forwarding (SOCKS proxy)

To stop background tunnel:
  ps aux | grep "ssh -L"
  kill [PID]
EOF
        ;;
esac
