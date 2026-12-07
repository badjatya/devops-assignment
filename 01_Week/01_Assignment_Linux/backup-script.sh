APP_DIR="/var/www/myapp"
BACKUP_DIR="/var/backups/myapp"
DATE=$(date +"%Y-%m-%d_%H-%M-%S")

# Check if application directory exists
if [ ! -d "$APP_DIR" ]; then
    echo "Application directory not found!"
    exit 1
fi

# Create backup with a unique timestamp
BACKUP_FILE="$BACKUP_DIR/myapp-$DATE.tar.gz"

tar -czf "$BACKUP_FILE" -C "$(dirname "$APP_DIR")" "$(basename "$APP_DIR")"

# Keep only the latest 7 backups
cd "$BACKUP_DIR" || exit 1

ls -1t myapp-*.tar.gz | tail -n +8 | while read -r file; do
    rm -f -- "$file"
done

echo "Backup completed: $BACKUP_FILE"