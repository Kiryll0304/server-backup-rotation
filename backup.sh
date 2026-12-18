#!/bin/bash

# Load configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/.env"

if [ ! -f "$ENV_FILE" ]; then
    echo "ERROR: Configuration file not found: $ENV_FILE"
    exit 1
fi

source "$ENV_FILE"

# Current date and time
DATE=$(date +"%Y-%m-%d_%H-%M-%S")

# Backup filenames
BACKUP_FILE="$BACKUP_DIR/backup_$DATE.tar.gz"
TEMP_BACKUP="$BACKUP_DIR/backup_$DATE.tar.gz.tmp"

# Create backup directory if it does not exist
if ! mkdir -p "$BACKUP_DIR"; then
    echo "ERROR: Cannot create backup directory: $BACKUP_DIR" | tee -a "$LOG_FILE"
    exit 1
fi

# Check write permissions
if [ ! -w "$BACKUP_DIR" ]; then
    echo "ERROR: No write permission for backup directory: $BACKUP_DIR" | tee -a "$LOG_FILE"
    exit 1
fi


AVAILABLE_MB=$(df -Pm "$BACKUP_DIR" | awk 'NR==2 {print $4}')

if [ -z "$AVAILABLE_MB" ] || [ "$AVAILABLE_MB" -lt "$MIN_FREE_MB" ]; then
    echo "ERROR: Not enough disk space! Available: ${AVAILABLE_MB:-unknown} MB" | tee -a "$LOG_FILE"
    exit 1
fi

echo "INFO: Available disk space: $AVAILABLE_MB MB" | tee -a "$LOG_FILE"

# Check source directory
if [ ! -d "$SOURCE_DIR" ]; then
    echo "ERROR: Source directory does not exist: $SOURCE_DIR" | tee -a "$LOG_FILE"
    exit 1
fi

if [ ! -r "$SOURCE_DIR" ] || [ ! -x "$SOURCE_DIR" ]; then
    echo "ERROR: Cannot read source directory: $SOURCE_DIR" | tee -a "$LOG_FILE"
    exit 1
fi

# Create temporary backup
if ! tar -czf "$TEMP_BACKUP" -C "$SOURCE_DIR" .; then
    echo "ERROR: Backup creation failed!" | tee -a "$LOG_FILE"
    rm -f -- "$TEMP_BACKUP"
    exit 1
fi

# Verify temporary backup integrity
if ! tar -tzf "$TEMP_BACKUP" > /dev/null 2>&1; then
    echo "ERROR: Backup integrity check failed!" | tee -a "$LOG_FILE"
    rm -f -- "$TEMP_BACKUP"
    exit 1
fi

# Move verified backup to final location
if ! mv -- "$TEMP_BACKUP" "$BACKUP_FILE"; then
    echo "ERROR: Cannot move backup to final location!" | tee -a "$LOG_FILE"
    rm -f -- "$TEMP_BACKUP"
    exit 1
fi

echo "SUCCESS: Backup created and verified: $BACKUP_FILE" | tee -a "$LOG_FILE"    

# Backup rotation
shopt -s nullglob
BACKUPS=("$BACKUP_DIR"/backup_*.tar.gz)
shopt -u nullglob

BACKUP_COUNT=${#BACKUPS[@]}

if [ "$BACKUP_COUNT" -gt "$RETENTION_COUNT" ]; then

    DELETE_COUNT=$((BACKUP_COUNT - RETENTION_COUNT))

    for ((i=0; i<DELETE_COUNT; i++)); do

        OLD_BACKUP="${BACKUPS[$i]}"

        if rm -- "$OLD_BACKUP"; then
            echo "ROTATION: Deleted old backup: $OLD_BACKUP" | tee -a "$LOG_FILE"
        else
            echo "ERROR: Failed to delete: $OLD_BACKUP" | tee -a "$LOG_FILE"
            exit 1
        fi

    done

fi

