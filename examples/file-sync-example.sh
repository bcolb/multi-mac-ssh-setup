#!/bin/bash
# Example: Sync files between MacBook and Mac Mini
# Usage: bash file-sync-example.sh

SERVER="macmini"  # Change to your server name from SSH config

echo "File Sync Examples"
echo "=================="
echo ""

# Example 1: Copy single file to server
echo "1. Copy file to server:"
echo "   scp document.pdf $SERVER:~/Documents/"
echo ""

# Example 2: Copy single file from server
echo "2. Copy file from server:"
echo "   scp $SERVER:~/Documents/report.pdf ~/Downloads/"
echo ""

# Example 3: Copy directory to server
echo "3. Copy directory to server:"
echo "   scp -r ~/projects/myapp $SERVER:~/projects/"
echo ""

# Example 4: Copy directory from server
echo "4. Copy directory from server:"
echo "   scp -r $SERVER:~/projects/myapp ~/projects/"
echo ""

# Example 5: Sync with rsync (recommended)
echo "5. Sync projects folder (one-way to server):"
echo "   rsync -avz --progress ~/projects/ $SERVER:~/projects/"
echo ""

# Example 6: Sync with rsync (one-way from server)
echo "6. Sync projects folder (one-way from server):"
echo "   rsync -avz --progress $SERVER:~/projects/ ~/projects/"
echo ""

# Example 7: Sync with rsync (with exclude patterns)
echo "7. Sync excluding certain files:"
cat << 'EOF'
   rsync -avz --progress \
       --exclude '.git' \
       --exclude 'node_modules' \
       --exclude '.DS_Store' \
       --exclude '__pycache__' \
       ~/projects/ macmini:~/projects/
EOF
echo ""

# Example 8: Dry run to see what would be synced
echo "8. Preview sync (dry run):"
echo "   rsync -avzn --progress ~/projects/ $SERVER:~/projects/"
echo ""

# Example 9: Two-way sync with backup
echo "9. Sync with backup of changed files:"
echo "   rsync -avz --progress --backup --backup-dir=~/backups ~/projects/ $SERVER:~/projects/"
echo ""

# Example 10: Sync only specific file types
echo "10. Sync only Python files:"
echo "    rsync -avz --progress --include='*.py' --exclude='*' ~/projects/ $SERVER:~/projects/"
echo ""

echo "Run any of these commands directly in your terminal."
echo ""
echo "Common rsync flags:"
echo "  -a  Archive mode (preserves permissions, timestamps, etc.)"
echo "  -v  Verbose output"
echo "  -z  Compress during transfer"
echo "  -n  Dry run (preview only)"
echo "  --progress  Show progress bar"
echo "  --delete  Delete files on destination that don't exist on source"
echo "  --exclude  Exclude files/folders matching pattern"
echo ""
