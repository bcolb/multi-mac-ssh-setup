#!/bin/bash
# SSH Client Setup for MacBook
# Configures SSH to connect to Mac Mini
# Run: bash setup-ssh-client.sh

set -e

echo "SSH Client Setup for MacBook"
echo "============================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if running on macOS
if [[ "$(uname)" != "Darwin" ]]; then
    echo -e "${RED}Error: This script is for macOS only${NC}"
    exit 1
fi

echo "This script will:"
echo "  1. Generate SSH key (if needed)"
echo "  2. Create SSH config for easy connection"
echo "  3. Copy key to Mac Mini for passwordless login"
echo "  4. Add helpful shell aliases"
echo "  5. Test the connection"
echo ""

read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled"
    exit 0
fi

echo ""
echo -e "${GREEN}Step 1: Collecting Server Information${NC}"
echo ""

read -p "Enter Mac Mini IP address (e.g., 192.168.1.100): " SERVER_IP
read -p "Enter your username on Mac Mini: " SERVER_USER
read -p "Enter a short name for this server (e.g., macmini): " SERVER_NAME

# Validate inputs
if [[ -z "$SERVER_IP" ]] || [[ -z "$SERVER_USER" ]] || [[ -z "$SERVER_NAME" ]]; then
    echo -e "${RED}Error: All fields are required${NC}"
    exit 1
fi

# Basic IP validation
if [[ ! $SERVER_IP =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
    echo -e "${YELLOW}Warning: IP address format looks invalid${NC}"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}Step 2: SSH Key Generation${NC}"
echo ""

# Check if SSH key exists
if [ -f ~/.ssh/id_ed25519 ]; then
    echo "SSH key already exists: ~/.ssh/id_ed25519"
    echo ""
    read -p "Use existing key? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Generating new key..."
        read -p "Enter your email for the key: " USER_EMAIL
        ssh-keygen -t ed25519 -C "$USER_EMAIL" -f ~/.ssh/id_ed25519_new
        SSH_KEY="~/.ssh/id_ed25519_new"
    else
        SSH_KEY="~/.ssh/id_ed25519"
    fi
else
    echo "No SSH key found. Generating new key..."
    read -p "Enter your email for the key: " USER_EMAIL
    ssh-keygen -t ed25519 -C "$USER_EMAIL"
    SSH_KEY="~/.ssh/id_ed25519"
fi

echo ""
echo -e "${GREEN}Step 3: Creating SSH Config${NC}"
echo ""

# Backup existing config if it exists
if [ -f ~/.ssh/config ]; then
    cp ~/.ssh/config ~/.ssh/config.backup
    echo "Backed up existing SSH config to ~/.ssh/config.backup"
fi

# Create .ssh directory if needed
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Check if entry already exists
if grep -q "Host $SERVER_NAME" ~/.ssh/config 2>/dev/null; then
    echo -e "${YELLOW}Entry for '$SERVER_NAME' already exists in SSH config${NC}"
    read -p "Overwrite? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Remove old entry
        sed -i.bak "/Host $SERVER_NAME/,/^$/d" ~/.ssh/config
    else
        echo "Skipping SSH config update"
        SKIP_CONFIG=true
    fi
fi

if [ "$SKIP_CONFIG" != "true" ]; then
    # Add new entry
    cat >> ~/.ssh/config << EOF

Host $SERVER_NAME
    HostName $SERVER_IP
    User $SERVER_USER
    IdentityFile $SSH_KEY
    ServerAliveInterval 60
    ServerAliveCountMax 3
EOF

    chmod 600 ~/.ssh/config
    echo -e "${GREEN}SSH config updated${NC}"
fi

echo ""
echo -e "${GREEN}Step 4: Copying SSH Key to Server${NC}"
echo ""

echo "Copying your public key to $SERVER_NAME..."
echo "You will need to enter your Mac Mini password:"
echo ""

if ssh-copy-id -i ${SSH_KEY}.pub $SERVER_USER@$SERVER_IP; then
    echo -e "${GREEN}SSH key copied successfully${NC}"
else
    echo -e "${RED}Failed to copy SSH key${NC}"
    echo ""
    echo "You can try manually:"
    echo "  cat ${SSH_KEY}.pub | ssh $SERVER_USER@$SERVER_IP 'cat >> ~/.ssh/authorized_keys'"
    exit 1
fi

echo ""
echo -e "${GREEN}Step 5: Testing Connection${NC}"
echo ""

echo "Testing passwordless connection to $SERVER_NAME..."
if ssh -o BatchMode=yes -o ConnectTimeout=10 $SERVER_NAME exit 2>/dev/null; then
    echo -e "${GREEN}Success! Passwordless SSH is working${NC}"
else
    echo -e "${YELLOW}Warning: Connection requires password${NC}"
    echo "SSH key may not be configured correctly"
fi

echo ""
echo -e "${GREEN}Step 6: Adding Shell Aliases${NC}"
echo ""

# Determine shell config file
if [ -f ~/.zshrc ]; then
    SHELL_RC=~/.zshrc
elif [ -f ~/.bashrc ]; then
    SHELL_RC=~/.bashrc
else
    echo -e "${YELLOW}No .zshrc or .bashrc found${NC}"
    read -p "Create ~/.zshrc? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        touch ~/.zshrc
        SHELL_RC=~/.zshrc
    else
        SHELL_RC=""
    fi
fi

if [ -n "$SHELL_RC" ]; then
    # Check if aliases already exist
    if grep -q "# SSH Aliases for $SERVER_NAME" "$SHELL_RC" 2>/dev/null; then
        echo "Aliases already exist in $SHELL_RC"
    else
        # Add aliases
        cat >> "$SHELL_RC" << EOF

# SSH Aliases for $SERVER_NAME
alias $SERVER_NAME='ssh $SERVER_NAME'
alias ${SERVER_NAME}-status='ssh $SERVER_NAME "top -l 1 | head -20"'
alias ${SERVER_NAME}-ip='ssh $SERVER_NAME "ifconfig en0 | grep \"inet \" | awk \"{print \\\$2}\""'
alias sync-to-${SERVER_NAME}='rsync -avz --progress ~/projects/ $SERVER_NAME:~/projects/'
alias sync-from-${SERVER_NAME}='rsync -avz --progress $SERVER_NAME:~/projects/ ~/projects/'

# Port forwarding aliases
alias ${SERVER_NAME}-ollama='ssh -L 11434:localhost:11434 -N -f $SERVER_NAME'
alias ${SERVER_NAME}-jupyter='ssh -L 8888:localhost:8888 $SERVER_NAME "cd ~/projects && jupyter lab --no-browser"'
EOF

        echo -e "${GREEN}Aliases added to $SHELL_RC${NC}"
        echo ""
        echo "Reload shell to use aliases:"
        echo "  source $SHELL_RC"
    fi
fi

echo ""
echo -e "${GREEN}Step 7: Creating Helper Scripts${NC}"
echo ""

# Create scripts directory
mkdir -p ~/scripts

# Create sync script
cat > ~/scripts/sync-projects.sh << EOF
#!/bin/bash
# Sync projects between MacBook and $SERVER_NAME

ACTION=\$1
PROJECT=\$2

if [ -z "\$ACTION" ]; then
    echo "Usage: sync-projects.sh [to|from|both] [project-name]"
    echo ""
    echo "Examples:"
    echo "  sync-projects.sh to              # Sync all projects to $SERVER_NAME"
    echo "  sync-projects.sh from            # Sync all projects from $SERVER_NAME"
    echo "  sync-projects.sh both            # Two-way sync"
    echo "  sync-projects.sh to myproject    # Sync specific project"
    exit 1
fi

if [ -n "\$PROJECT" ]; then
    SRC="~/projects/\$PROJECT/"
    DEST="~/projects/\$PROJECT/"
else
    SRC="~/projects/"
    DEST="~/projects/"
fi

case \$ACTION in
    to)
        echo "Syncing to $SERVER_NAME..."
        rsync -avz --progress "\$SRC" $SERVER_NAME:"\$DEST"
        ;;
    from)
        echo "Syncing from $SERVER_NAME..."
        rsync -avz --progress $SERVER_NAME:"\$DEST" "\$SRC"
        ;;
    both)
        echo "Two-way sync with $SERVER_NAME..."
        rsync -avz --progress "\$SRC" $SERVER_NAME:"\$DEST"
        rsync -avz --progress $SERVER_NAME:"\$DEST" "\$SRC"
        ;;
    *)
        echo "Invalid action: \$ACTION"
        echo "Use: to, from, or both"
        exit 1
        ;;
esac

echo "Sync complete!"
EOF

chmod +x ~/scripts/sync-projects.sh
echo "Created: ~/scripts/sync-projects.sh"

# Create port forward script
cat > ~/scripts/port-forward.sh << EOF
#!/bin/bash
# Port forwarding to $SERVER_NAME

SERVICE=\$1

if [ -z "\$SERVICE" ]; then
    echo "Usage: port-forward.sh [ollama|jupyter|custom]"
    echo ""
    echo "Examples:"
    echo "  port-forward.sh ollama      # Forward Ollama (11434)"
    echo "  port-forward.sh jupyter     # Forward Jupyter (8888)"
    echo "  port-forward.sh 8000:8000   # Custom port forward"
    exit 1
fi

case \$SERVICE in
    ollama)
        echo "Forwarding Ollama port 11434..."
        ssh -L 11434:localhost:11434 -N $SERVER_NAME
        ;;
    jupyter)
        echo "Forwarding Jupyter port 8888..."
        ssh -L 8888:localhost:8888 -N $SERVER_NAME
        ;;
    *)
        echo "Forwarding custom port: \$SERVICE"
        ssh -L "\$SERVICE" -N $SERVER_NAME
        ;;
esac
EOF

chmod +x ~/scripts/port-forward.sh
echo "Created: ~/scripts/port-forward.sh"

echo ""
echo -e "${GREEN}Setup Complete!${NC}"
echo ""
echo "========================================="
echo "CONFIGURATION SUMMARY"
echo "========================================="
echo ""
echo -e "Server Name: ${GREEN}$SERVER_NAME${NC}"
echo -e "Server IP:   ${GREEN}$SERVER_IP${NC}"
echo -e "Username:    ${GREEN}$SERVER_USER${NC}"
echo -e "SSH Key:     ${GREEN}$SSH_KEY${NC}"
echo ""
echo "Quick Start:"
echo ""
echo "  1. Connect to server:"
echo "     ssh $SERVER_NAME"
echo ""
echo "  2. Copy file to server:"
echo "     scp file.txt $SERVER_NAME:~/"
echo ""
echo "  3. Copy file from server:"
echo "     scp $SERVER_NAME:~/file.txt ~/"
echo ""
echo "  4. Sync projects:"
echo "     ~/scripts/sync-projects.sh to"
echo ""
echo "  5. Port forward Ollama:"
echo "     ~/scripts/port-forward.sh ollama"
echo ""
echo "Available aliases (after reloading shell):"
echo "  $SERVER_NAME              # Connect"
echo "  ${SERVER_NAME}-status     # Show status"
echo "  ${SERVER_NAME}-ip         # Show IP"
echo "  sync-to-${SERVER_NAME}    # Sync projects to server"
echo "  sync-from-${SERVER_NAME}  # Sync projects from server"
echo ""
echo "Reload shell to activate aliases:"
echo "  source $SHELL_RC"
echo ""
