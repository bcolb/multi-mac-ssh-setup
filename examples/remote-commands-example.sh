#!/bin/bash
# Example: Running commands remotely via SSH
# Usage: bash remote-commands-example.sh

SERVER="macmini"  # Change to your server name from SSH config

echo "Remote Command Examples"
echo "======================="
echo ""

# Example 1: Run single command
echo "1. Check disk usage on server:"
echo "   ssh $SERVER 'df -h'"
echo ""
ssh $SERVER 'df -h'
echo ""

# Example 2: Check running processes
echo "2. Show top processes:"
echo "   ssh $SERVER 'top -l 1 | head -20'"
echo ""

# Example 3: Check Python version
echo "3. Check Python version:"
echo "   ssh $SERVER 'python3 --version'"
echo ""
ssh $SERVER 'python3 --version'
echo ""

# Example 4: List Ollama models
echo "4. List Ollama models:"
echo "   ssh $SERVER 'ollama list'"
echo ""

# Example 5: Check system info
echo "5. System information:"
cat << 'EOF'
   ssh macmini '
       echo "Hostname: $(hostname)"
       echo "OS: $(sw_vers -productName) $(sw_vers -productVersion)"
       echo "Uptime: $(uptime)"
       echo "Memory: $(top -l 1 | grep PhysMem)"
   '
EOF
echo ""

# Example 6: Find files
echo "6. Find Python files in projects:"
echo "   ssh $SERVER 'find ~/projects -name \"*.py\" -type f | head -10'"
echo ""

# Example 7: Check if service is running
echo "7. Check if Ollama is running:"
echo "   ssh $SERVER 'brew services list | grep ollama'"
echo ""

# Example 8: Git operations
echo "8. Git status of all projects:"
cat << 'EOF'
   ssh macmini '
       for dir in ~/projects/*/; do
           echo "=== $dir ==="
           cd "$dir" && git status -s
       done
   '
EOF
echo ""

# Example 9: Start service remotely
echo "9. Start Jupyter Lab:"
echo "   ssh $SERVER 'cd ~/projects && nohup jupyter lab --no-browser > jupyter.log 2>&1 &'"
echo ""

# Example 10: Download and extract
echo "10. Download and extract file:"
cat << 'EOF'
   ssh macmini '
       cd ~/Downloads
       curl -LO https://example.com/file.tar.gz
       tar -xzf file.tar.gz
       rm file.tar.gz
   '
EOF
echo ""

# Example 11: Monitor logs
echo "11. Monitor logs in real-time:"
echo "    ssh $SERVER 'tail -f ~/services/myapp.log'"
echo ""

# Example 12: Execute local script on remote
echo "12. Execute local script on remote server:"
echo "    ssh $SERVER 'bash -s' < local-script.sh"
echo ""

# Example 13: Chain commands
echo "13. Update and restart service:"
cat << 'EOF'
   ssh macmini '
       cd ~/projects/myapp &&
       git pull &&
       pip install -r requirements.txt &&
       sudo systemctl restart myapp
   '
EOF
echo ""

# Example 14: Backup database
echo "14. Backup PostgreSQL database:"
cat << 'EOF'
   ssh macmini "
       pg_dump mydatabase | gzip > ~/backups/db_$(date +%Y%m%d).sql.gz
   "
EOF
echo ""

# Example 15: Check multiple servers
echo "15. Check status across multiple servers:"
cat << 'EOF'
   for server in macmini macbook-pro mac-studio; do
       echo "=== $server ==="
       ssh $server 'uptime'
   done
EOF
echo ""

echo "Advanced Examples"
echo "================="
echo ""

# Heredoc example
echo "Using heredoc for multi-line scripts:"
cat << 'EOF'
ssh macmini << 'ENDSSH'
    cd ~/projects
    
    echo "Active Python environments:"
    pyenv versions
    
    echo ""
    echo "Disk usage by project:"
    du -sh */ | sort -h
    
    echo ""
    echo "Git repositories needing attention:"
    for dir in */; do
        cd "$dir"
        if [ -d .git ]; then
            status=$(git status --porcelain)
            if [ -n "$status" ]; then
                echo "$dir has uncommitted changes"
            fi
        fi
        cd ..
    done
ENDSSH
EOF
echo ""

echo "Run any of these examples by copying the commands after the description."
echo ""
echo "Tips:"
echo "  - Use single quotes to prevent local variable expansion"
echo "  - Use double quotes when you need local variables"
echo "  - Use heredoc (<<) for complex multi-line scripts"
echo "  - Chain commands with && for sequential execution"
echo "  - Use nohup for background processes that survive SSH disconnect"
echo ""
