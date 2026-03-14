# SSH Troubleshooting Guide

Common SSH issues and their solutions for Mac-to-Mac connections.

## Connection Issues

### Connection Refused

**Problem:** `ssh: connect to host 192.168.1.100 port 22: Connection refused`

**Causes:**
- SSH not enabled on server
- Firewall blocking connection
- Wrong IP address
- Server not on network

**Solutions:**

1. **Verify SSH is enabled on server**
   ```bash
   # On Mac Mini
   sudo systemsetup -getremotelogin
   # Should show: Remote Login: On
   
   # If not enabled
   sudo systemsetup -setremotelogin on
   ```

2. **Check if SSH daemon is running**
   ```bash
   # On Mac Mini
   sudo launchctl list | grep ssh
   # Should show: com.openssh.sshd
   
   # Restart if needed
   sudo launchctl unload /System/Library/LaunchDaemons/ssh.plist
   sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist
   ```

3. **Verify IP address**
   ```bash
   # On Mac Mini
   ifconfig en0 | grep "inet "
   # Or
   ipconfig getifaddr en0
   ```

4. **Check firewall settings**
   ```bash
   # System Settings > Network > Firewall
   # Ensure SSH is allowed
   
   # Or via command line
   sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
   ```

### Connection Timeout

**Problem:** Connection hangs and eventually times out

**Causes:**
- Devices on different networks
- Network firewall blocking SSH
- Router configuration issues

**Solutions:**

1. **Verify both devices on same network**
   ```bash
   # On MacBook
   ping 192.168.1.100
   
   # Should get replies, not timeout
   ```

2. **Check network connectivity**
   ```bash
   # On MacBook
   traceroute 192.168.1.100
   
   # Should show direct connection (1 hop)
   ```

3. **Try connecting by hostname instead of IP**
   ```bash
   ssh username@macmini.local
   ```

4. **Check router settings**
   - Login to router admin panel
   - Verify both devices connected to same WiFi network
   - Check for client isolation settings (disable if enabled)

### Permission Denied (publickey)

**Problem:** `Permission denied (publickey,password,keyboard-interactive)`

**Causes:**
- SSH key not copied to server
- Wrong SSH key specified
- Incorrect permissions on .ssh directory
- Server doesn't have key in authorized_keys

**Solutions:**

1. **Copy SSH key to server**
   ```bash
   # On MacBook
   ssh-copy-id -i ~/.ssh/id_ed25519.pub username@192.168.1.100
   ```

2. **Verify key on server**
   ```bash
   # On Mac Mini
   cat ~/.ssh/authorized_keys
   # Should contain your public key
   ```

3. **Check permissions**
   ```bash
   # On Mac Mini
   chmod 700 ~/.ssh
   chmod 600 ~/.ssh/authorized_keys
   
   # On MacBook
   chmod 600 ~/.ssh/config
   chmod 600 ~/.ssh/id_ed25519
   chmod 644 ~/.ssh/id_ed25519.pub
   ```

4. **Test with password temporarily**
   ```bash
   # On MacBook
   ssh -o PubkeyAuthentication=no username@192.168.1.100
   ```

### Permission Denied (password)

**Problem:** SSH asks for password but rejects correct password

**Causes:**
- Wrong username
- Wrong password
- Account locked
- Password authentication disabled

**Solutions:**

1. **Verify username**
   ```bash
   # On Mac Mini
   whoami
   # Use this exact username for SSH
   ```

2. **Check password authentication setting**
   ```bash
   # On Mac Mini
   sudo cat /etc/ssh/sshd_config | grep PasswordAuthentication
   
   # If shows: PasswordAuthentication no
   # Temporarily enable it
   sudo nano /etc/ssh/sshd_config
   # Change to: PasswordAuthentication yes
   # Restart SSH
   sudo launchctl unload /System/Library/LaunchDaemons/ssh.plist
   sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist
   ```

3. **Reset password if needed**
   ```bash
   # On Mac Mini (as admin)
   sudo passwd username
   ```

## SSH Key Issues

### SSH Key Not Working

**Problem:** SSH still asks for password despite having key

**Solutions:**

1. **Verify SSH agent has key**
   ```bash
   # On MacBook
   ssh-add -l
   # Should list your key
   
   # If not listed, add it
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```

2. **Check SSH config uses correct key**
   ```bash
   # On MacBook
   cat ~/.ssh/config
   # Verify IdentityFile path is correct
   ```

3. **Test key manually**
   ```bash
   ssh -i ~/.ssh/id_ed25519 username@192.168.1.100
   ```

4. **Generate new key if corrupted**
   ```bash
   ssh-keygen -t ed25519 -C "your@email.com" -f ~/.ssh/id_ed25519_new
   ssh-copy-id -i ~/.ssh/id_ed25519_new.pub username@192.168.1.100
   ```

### Can't Find SSH Key

**Problem:** `Could not open a connection to your authentication agent`

**Solutions:**

1. **Start SSH agent**
   ```bash
   eval "$(ssh-agent -s)"
   ```

2. **Add key to agent**
   ```bash
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```

3. **Make permanent by adding to config**
   ```bash
   cat >> ~/.ssh/config << 'EOF'
   Host *
       UseKeychain yes
       AddKeysToAgent yes
   EOF
   ```

## Network Issues

### IP Address Changed

**Problem:** Connection worked before, now fails

**Causes:**
- Mac Mini got new IP from DHCP
- Network changed

**Solutions:**

1. **Find new IP address**
   ```bash
   # On Mac Mini
   ifconfig en0 | grep "inet " | awk '{print $2}'
   ```

2. **Update SSH config**
   ```bash
   # On MacBook
   nano ~/.ssh/config
   # Update HostName to new IP
   ```

3. **Set static IP on Mac Mini**
   - System Settings > Network > Wi-Fi/Ethernet
   - Click Details > TCP/IP
   - Configure IPv4: Manually
   - Enter static IP, subnet mask, router

4. **Or set DHCP reservation on router**
   - Login to router admin
   - Reserve IP for Mac Mini's MAC address

### Hostname Not Resolving

**Problem:** `ssh macmini.local` doesn't work

**Solutions:**

1. **Use IP address instead**
   ```bash
   ssh username@192.168.1.100
   ```

2. **Check mDNS/Bonjour is working**
   ```bash
   dns-sd -B _ssh._tcp
   # Should list SSH servers on network
   ```

3. **Add to /etc/hosts**
   ```bash
   # On MacBook
   sudo nano /etc/hosts
   # Add line:
   192.168.1.100  macmini macmini.local
   ```

## File Transfer Issues

### SCP Fails with Permission Error

**Problem:** `scp: /path/to/file: Permission denied`

**Solutions:**

1. **Check target directory permissions**
   ```bash
   ssh macmini 'ls -ld ~/target-directory'
   # Should be writable by your user
   ```

2. **Use sudo for system files**
   ```bash
   # Copy to temp location first
   scp file.txt macmini:/tmp/
   # Then move with sudo
   ssh macmini 'sudo mv /tmp/file.txt /final/location/'
   ```

3. **Check disk space**
   ```bash
   ssh macmini 'df -h'
   ```

### Rsync Hangs or Fails

**Problem:** rsync appears to hang or fails mid-transfer

**Solutions:**

1. **Use compression and limit bandwidth**
   ```bash
   rsync -avz --bwlimit=10000 source/ macmini:dest/
   ```

2. **Resume interrupted transfer**
   ```bash
   rsync -avz --partial --progress source/ macmini:dest/
   ```

3. **Exclude large/unnecessary files**
   ```bash
   rsync -avz --exclude 'node_modules' --exclude '.git' source/ macmini:dest/
   ```

4. **Check for SSH timeout**
   ```bash
   # Add to ~/.ssh/config
   Host macmini
       ServerAliveInterval 60
       ServerAliveCountMax 3
   ```

## Port Forwarding Issues

### Port Already in Use

**Problem:** `bind: Address already in use`

**Solutions:**

1. **Find process using port**
   ```bash
   lsof -i :11434
   # Note the PID
   ```

2. **Kill the process**
   ```bash
   kill [PID]
   ```

3. **Use different local port**
   ```bash
   ssh -L 11435:localhost:11434 -N macmini
   # Access via localhost:11435 instead
   ```

### Can't Access Forwarded Port

**Problem:** Port forward established but can't connect

**Solutions:**

1. **Verify tunnel is active**
   ```bash
   ps aux | grep "ssh -L"
   ```

2. **Check service is running on server**
   ```bash
   ssh macmini 'lsof -i :11434'
   ```

3. **Test with curl**
   ```bash
   curl http://localhost:11434
   ```

4. **Check firewall on MacBook**
   - System Settings > Network > Firewall
   - Temporarily disable to test

## Performance Issues

### Slow Connection

**Problem:** SSH connection is very slow

**Solutions:**

1. **Disable DNS lookup**
   ```bash
   # Add to SSH config
   Host macmini
       GSSAPIAuthentication no
       UseDNS no
   ```

2. **Use faster encryption**
   ```bash
   Host macmini
       Ciphers aes128-gcm@openssh.com
       Compression yes
   ```

3. **Check network latency**
   ```bash
   ping -c 10 192.168.1.100
   # Should be <5ms on local network
   ```

4. **Reduce MTU if on WiFi**
   ```bash
   # On MacBook
   sudo ifconfig en0 mtu 1400
   ```

### File Transfer Slow

**Problem:** scp/rsync very slow

**Solutions:**

1. **Use rsync with compression**
   ```bash
   rsync -avz source/ macmini:dest/
   ```

2. **Limit bandwidth to prevent congestion**
   ```bash
   rsync -avz --bwlimit=50000 source/ macmini:dest/
   ```

3. **Use wired connection instead of WiFi**
   - Connect both Macs via Ethernet for faster speeds

## Diagnostic Commands

```bash
# Test basic connectivity
ping 192.168.1.100

# Test SSH connection verbosely
ssh -vvv macmini

# Check SSH config syntax
ssh -G macmini

# List SSH keys in agent
ssh-add -l

# View SSH connection options
ssh -o LogLevel=DEBUG3 macmini

# Check which key is being used
ssh -v macmini 2>&1 | grep "identity file"

# Test connection without config file
ssh -F /dev/null username@192.168.1.100

# Check server SSH logs
ssh macmini 'sudo log show --predicate "process == \"sshd\"" --last 1h'
```

## Getting More Help

If you're still experiencing issues:

1. Check SSH server logs on Mac Mini:
   ```bash
   sudo log show --predicate 'process == "sshd"' --last 1h --info
   ```

2. Check SSH client debug output:
   ```bash
   ssh -vvv macmini
   ```

3. Verify network configuration:
   ```bash
   ifconfig
   netstat -rn
   ```

4. Test with minimal configuration:
   ```bash
   ssh -F /dev/null -i ~/.ssh/id_ed25519 username@192.168.1.100
   ```
