# SSH Aliases for Shell
# Add to ~/.zshrc or ~/.bashrc

# Connection shortcuts
alias macmini='ssh macmini'
alias macmini-status='ssh macmini "top -l 1 | head -20"'
alias macmini-ip='ssh macmini "ifconfig en0 | grep \"inet \" | awk \"{print \\\$2}\""'
alias macmini-uptime='ssh macmini "uptime"'

# File sync shortcuts
alias sync-to-mini='rsync -avz --progress ~/projects/ macmini:~/projects/'
alias sync-from-mini='rsync -avz --progress macmini:~/projects/ ~/projects/'

# Service-specific shortcuts
alias macmini-ollama='ssh macmini "ollama list"'
alias macmini-jupyter='ssh -L 8888:localhost:8888 macmini "cd ~/projects && jupyter lab --no-browser"'
alias macmini-restart='ssh macmini "sudo shutdown -r now"'

# Port forwarding shortcuts
alias forward-ollama='ssh -L 11434:localhost:11434 -N -f macmini && echo "Ollama forwarded to localhost:11434"'
alias forward-jupyter='ssh -L 8888:localhost:8888 -N -f macmini && echo "Jupyter forwarded to localhost:8888"'

# Kill all SSH port forwards
alias kill-forwards='pkill -f "ssh -L"'

# List active SSH connections
alias ssh-list='ps aux | grep ssh | grep -v grep'

# Quick backup to Mac Mini
alias backup-to-mini='rsync -avz --progress --exclude ".git" --exclude "node_modules" --exclude "__pycache__" ~/projects/ macmini:~/backups/$(date +%Y%m%d)/'

# Sync specific project
sync-project() {
    if [ -z "$1" ]; then
        echo "Usage: sync-project <project-name> [to|from]"
        echo "Example: sync-project myapp to"
        return 1
    fi
    
    PROJECT=$1
    DIRECTION=${2:-to}
    
    if [ "$DIRECTION" = "to" ]; then
        rsync -avz --progress ~/projects/$PROJECT/ macmini:~/projects/$PROJECT/
    elif [ "$DIRECTION" = "from" ]; then
        rsync -avz --progress macmini:~/projects/$PROJECT/ ~/projects/$PROJECT/
    else
        echo "Direction must be 'to' or 'from'"
        return 1
    fi
}

# Execute command on Mac Mini
mini() {
    ssh macmini "$@"
}

# Copy file to Mac Mini
to-mini() {
    scp -r "$1" macmini:~/
}

# Copy file from Mac Mini
from-mini() {
    scp -r macmini:~/"$1" ./
}

# Usage examples:
#   macmini                    # Connect to Mac Mini
#   macmini-status             # Show Mac Mini system status
#   sync-to-mini               # Sync all projects to Mac Mini
#   sync-project myapp to      # Sync specific project to Mac Mini
#   mini 'ls -la ~/projects'   # Run command on Mac Mini
#   to-mini file.txt           # Copy file to Mac Mini
#   from-mini file.txt         # Copy file from Mac Mini
#   forward-ollama             # Start Ollama port forward in background
