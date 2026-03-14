# SSH Setup for Mac-to-Mac Connections

Simple scripts and configuration for setting up secure SSH connections between Macs (MacBook to Mac Mini, or any Mac-to-Mac setup). Tested primarily with a Macbook Air to Mac Mini.

## Overview

This repository contains scripts and configuration files to:

- Enable SSH on Mac Mini (server)
- Configure SSH client on MacBook (client)
- Set up passwordless authentication with SSH keys
- Create convenient aliases and shortcuts
- Provide useful SSH commands and workflows

## Quick Start

### On Mac Mini (Server)

```bash
# Clone this repository
git clone https://github.com/bcolb/ssh-setup.git
cd ssh-setup

# Run server setup
bash setup-ssh-server.sh

# Note the IP address shown at the end
```

### On MacBook Air/Pro (Client)

```bash
# Clone this repository
git clone https://github.com/bcolb/ssh-setup.git
cd ssh-setup

# Run client setup
bash setup-ssh-client.sh

# Follow the prompts to enter Mac Mini IP and username
```

That's it! You can now connect with:

```bash
ssh macmini
```

## What Gets Configured

### Server (Mac Mini)

- Remote Login enabled
- SSH daemon running
- Firewall configured (if enabled)
- Authorized keys set up
- Static IP recommendation

### Client (MacBook)

- SSH config file created (`~/.ssh/config`)
- SSH keys generated (if needed)
- Public key copied to server
- Helpful aliases added to shell
- Example scripts created

## Files in This Repository

| File | Purpose |
|------|---------|
| `setup-ssh-server.sh` | Configure Mac Mini as SSH server |
| `setup-ssh-client.sh` | Configure MacBook as SSH client |
| `ssh-config-template` | Template for ~/.ssh/config |
| `ssh-aliases.sh` | Useful shell aliases |
| `examples/` | Example SSH commands and workflows |
| `README.md` | This file |
| `TROUBLESHOOTING.md` | Common issues and solutions |

## Manual Setup

If you prefer to set up manually, follow these steps:

### Server Setup (Mac Mini)

1. Enable Remote Login:
   ```bash
   # System Settings > General > Sharing > Remote Login
   # Or via command line:
   sudo systemsetup -setremotelogin on
   ```

2. Find your IP address:
   ```bash
   ifconfig en0 | grep "inet " | awk '{print $2}'
   ```

3. Verify SSH is running:
   ```bash
   sudo systemsetup -getremotelogin
   ```

### Client Setup (MacBook)

1. Generate SSH key (if you don't have one):
   ```bash
   ssh-keygen -t ed25519 -C "your.email@example.com"
   ```

2. Copy key to server:
   ```bash
   ssh-copy-id -i ~/.ssh/id_ed25519.pub username@192.168.1.100
   ```

3. Create SSH config:
   ```bash
   cat >> ~/.ssh/config << 'EOF'
   Host macmini
       HostName 192.168.1.100
       User yourusername
       IdentityFile ~/.ssh/id_ed25519
       ServerAliveInterval 60
   EOF
   ```

4. Test connection:
   ```bash
   ssh macmini
   ```

## Common Use Cases

### Basic Connection

```bash
# Connect to Mac Mini
ssh macmini

# Run single command
ssh macmini 'ls -la ~/projects'

# Check Mac Mini status
ssh macmini 'top -l 1 | head -20'
```

### File Transfer

```bash
# Copy file to Mac Mini
scp file.txt macmini:~/projects/

# Copy file from Mac Mini
scp macmini:~/projects/file.txt ~/Downloads/

# Copy directory (recursive)
scp -r ~/projects/myapp macmini:~/projects/

# Sync with rsync (faster, smarter)
rsync -avz --progress ~/projects/ macmini:~/projects/
```

### Port Forwarding

```bash
# Access Mac Mini's Jupyter Lab from MacBook
ssh -L 8888:localhost:8888 macmini
# Then open: http://localhost:8888

# Access Mac Mini's Ollama from MacBook
ssh -L 11434:localhost:11434 macmini
# Then use: http://localhost:11434

# Keep tunnel open in background
ssh -L 11434:localhost:11434 -N -f macmini
```

### Remote Development

```bash
# Edit files on Mac Mini using local VS Code
# Install "Remote - SSH" extension in VS Code
# Then: Cmd+Shift+P > "Remote-SSH: Connect to Host" > macmini

# Or use vim/nano over SSH
ssh macmini
nano ~/projects/myapp/main.py
```

## Useful Aliases

After running `setup-ssh-client.sh`, these aliases are available:

```bash
# Connection
macmini                 # Connect to Mac Mini
macmini-status          # Show Mac Mini system status
macmini-ip              # Show Mac Mini IP address

# File sync
sync-to-mini            # Sync ~/projects to Mac Mini
sync-from-mini          # Sync from Mac Mini to local
sync-project <name>     # Sync specific project

# Services
macmini-ollama          # List Ollama models on Mac Mini
macmini-jupyter         # Start Jupyter Lab on Mac Mini
macmini-restart         # Restart Mac Mini
```

## Advanced Configuration

### Static IP for Mac Mini

**Option 1: Router DHCP Reservation (Recommended)**
1. Login to router admin panel
2. Find DHCP/LAN settings
3. Reserve IP for Mac Mini's MAC address
4. Mac Mini always gets same IP

**Option 2: Static IP on Mac Mini**
1. System Settings > Network > Wi-Fi/Ethernet
2. Click Details > TCP/IP
3. Configure IPv4: Manually
4. Set IP: 192.168.1.100
5. Subnet: 255.255.255.0
6. Router: 192.168.1.1

### Multiple Servers

You can configure multiple Macs in `~/.ssh/config`:

```bash
Host macmini
    HostName 192.168.1.100
    User username
    IdentityFile ~/.ssh/id_ed25519

Host macbook-pro
    HostName 192.168.1.101
    User username
    IdentityFile ~/.ssh/id_ed25519

Host work-mac
    HostName 192.168.1.102
    User workuser
    IdentityFile ~/.ssh/id_work
```

### SSH Key with Passphrase

For extra security, add a passphrase to your SSH key:

```bash
# Generate key with passphrase
ssh-keygen -t ed25519 -C "your.email@example.com"
# Enter passphrase when prompted

# Use ssh-agent to avoid typing passphrase repeatedly
eval "$(ssh-agent -s)"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519

# Add to macOS Keychain permanently
cat >> ~/.ssh/config << 'EOF'
Host *
    UseKeychain yes
    AddKeysToAgent yes
EOF
```

### Disable Password Authentication (More Secure)

After SSH keys work, disable password login:

```bash
# On Mac Mini
sudo nano /etc/ssh/sshd_config

# Change these lines:
PasswordAuthentication no
ChallengeResponseAuthentication no

# Save and restart SSH
sudo launchctl unload /System/Library/LaunchDaemons/ssh.plist
sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist
```

## Security Best Practices

1. **Use SSH keys** instead of passwords
2. **Add passphrase** to SSH keys for extra security
3. **Limit users** who can SSH (System Settings > Sharing)
4. **Enable firewall** on Mac Mini
5. **Keep macOS updated** on both machines
6. **Use strong passwords** for user accounts
7. **Disable password auth** after keys are working
8. **Monitor SSH logs** occasionally

```bash
# Check SSH login attempts
sudo log show --predicate 'process == "sshd"' --last 1h
```

## Troubleshooting

See [TROUBLESHOOTING.md](TROUBLESHOOTING.md) for solutions to common issues:

- Connection refused
- Permission denied
- Timeout errors
- Firewall issues
- Key authentication problems
- Network connectivity

## Example Workflows

See the `examples/` directory for:

- File backup scripts
- Remote development setup
- Port forwarding examples
- Automated deployment scripts
- Monitoring scripts

## Uninstall

### Remove Client Configuration

```bash
# Remove SSH config entry
nano ~/.ssh/config
# Delete the 'Host macmini' section

# Remove aliases
nano ~/.zshrc
# Delete SSH aliases section

# Remove public key from server
ssh macmini 'nano ~/.ssh/authorized_keys'
# Delete your key line
```

### Disable Server

```bash
# On Mac Mini
sudo systemsetup -setremotelogin off

# Or via System Settings
# System Settings > General > Sharing > Remote Login (toggle off)
```

## Related Projects

- [macbook-setup](https://github.com/bcolb/macbook-setup) - MacBook development environment
- [mac-mini-setup](https://github.com/bcolb/mac-mini-setup) - Mac Mini AI server setup
- [heartbeat-client](https://github.com/bcolb/heartbeat-client) - Device monitoring

## Contributing

Suggestions and improvements welcome! Please open an issue or pull request.

## License

MIT

## Author

Brice Colbert

---

**Quick Reference:**

```bash
# Setup
bash setup-ssh-server.sh    # On Mac Mini
bash setup-ssh-client.sh    # On MacBook

# Connect
ssh macmini

# Copy files
scp file.txt macmini:~/
scp macmini:~/file.txt ~/

# Port forward
ssh -L 8888:localhost:8888 macmini

# Sync projects
rsync -avz ~/projects/ macmini:~/projects/
```
