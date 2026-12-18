# Server Backup Rotation

A Bash-based automated backup solution for Linux servers. The script creates compressed backups, verifies archive integrity, manages backup retention, checks available disk space, and logs operations.

## Features

- **Automated backups** — creates compressed `.tar.gz` archives.
- **Disk space check** — verifies that at least 1 GB of free space is available.
- **Source validation** — checks source directory existence and read permissions.
- **Backup integrity verification** — tests archives before marking them as complete.
- **Temporary backup files** — prevents incomplete archives from appearing as valid backups.
- **Backup rotation** — keeps the 5 most recent backups and removes older ones.
- **Logging** — records backup operations and errors.
- **Cron integration** — supports automatic daily backups.

## Project Structure

```text
server-backup-rotation/
├── backup.sh
├── .env.example
├── .gitignore
├── README.md
└── logs/
    └── .gitkeep
```

## Requirements

- Linux
- Bash
- GNU tar
- cron
- Standard utilities: `df`, `awk`, `find`, `mv`, `rm`

## Configuration

Edit the configuration variables at the beginning of `backup.sh`:

```bash
SOURCE_DIR="$HOME/backup-test/data"
BACKUP_DIR="$HOME/server-backups"
LOG_FILE="$HOME/server-backup-rotation/logs/backup.log"
RETENTION_COUNT=5
```

Set the source directory, backup destination, log file, and retention count according to your environment.

The minimum required free disk space is configured using `MIN_FREE_MB` (default: 1024 MB).

## Usage

Make the script executable:

```bash
chmod +x backup.sh
```

Run a backup manually:

```bash
./backup.sh
```

Check backup files:

```bash
ls -lh ~/server-backups/
```

Check the backup log:

```bash
tail -n 20 logs/backup.log
```

## Automated Backups with Cron

Open the current user's crontab:

```bash
crontab -e
```

Add the following entry to run backups every day at 02:00:

```cron
0 2 * * * /bin/bash /home/kiryll/server-backup-rotation/backup.sh >> /home/kiryll/server-backup-rotation/logs/cron.log 2>&1
```

Check scheduled tasks:

```bash
crontab -l
```

## Backup Retention

The script keeps the 5 most recent backup archives and automatically removes older ones.

## Logs

- `logs/backup.log` — backup operations, integrity checks, and rotation events.
- `logs/cron.log` — output from scheduled Cron executions.

## Testing

The project was tested on Ubuntu Linux.

Tested functionality:

- Successful backup creation.
- Archive integrity verification.
- Disk space validation.
- Source and destination permission checks.
- Backup rotation.
- Automated execution through Cron.

## Disclaimer

This project was developed for learning and practicing Linux system administration and Bash scripting. For production environments, additional features such as off-site backups, encryption, monitoring, and recovery testing are recommended.
