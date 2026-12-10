# 01 Assignment Permissions Part

I am setting permissions for below directories inside `/opt/company-app/` using `Access Control Lists`

1. Applications Directory
2. Logs
3. Backups
4. Configuration

## 1.1 Permissions for Applications Directory for each group

- **developers**: `rwx`
- **devops**: `rwx`
- **monitoring**: `none`

### 1.1.1 Check current permission

```bash
ls -ld /opt/company-app/application_files
```

### 1.1.2 Output for 1.1.1

```txt
drwxr-xr-x 2 root root 4096 Dec  4 12:13 application_files/
```

The owner is `root` and group is also `root`

### 1.1.3 Change owner group to developers

```bash
sudo chgrp developers /opt/company-app/applications_files
```

### 1.1.4 Verify Group Change

```bash
ls -ld /opt/company-app/applications_files
```

### 1.1.5 Output for 1.1.4

```txt
drwxr-xr-x 2 root developers 4096 Dec  4 12:13 application_files/
```

### 1.1.6 Adding `devops` group with `rwx` permission

```bash
sudo setfacl -m g:devops:rwx /opt/company-app/application_files
sudo setfacl -d -m g:developers:rwx,g:devops:rwx /opt/company-app/application_files/
```

### 1.1.7 Verifying `devops` group is added with `rx` permission

```bash
getfacl /opt/company-app/application_files/
```

### 1.1.8 Output for 1.1.7

```txt
# file: opt/company-app/application_files
# owner: root
# group: developers
# flags: -s-
user::rwx
group::r-x
group:devops:rwx
mask::rwx
other::---
default:user::rwx
default:group::r-x
default:group:developers:rwx
default:group:devops:rwx
default:mask::rwx
default:other::---
```

### 1.1.9 Setting Permission

```bash
sudo chmod 2770 /opt/company-app/application_files
```

I have used setgid to `2` so that new files and folder inside this directory inherit permissions from parent directory and others does not have any access.

### 1.1.10 Verify Permissions for application_files

```bash
ls -ld /opt/company-app/application_files
```

### 1.1.11 Output for 1.1.10

```txt
drwxrws---+ 2 root developers 4096 Dec  4 12:13 application_files/
```

## 1.2 Permissions for Logs Directory for each group

- **developers**: `none`
- **devops**: `rwx`
- **monitoring**: `rx`

### 1.2.1 Check current permission

```bash
ls -ld /opt/company-app/logs
```

### 1.2.2 Output for 1.2.1

```txt
drwxr-xr-x 2 root root 4096 Dec  4 12:13 logs/
```

### 1.2.3 Change owner group to devops

```bash
sudo chgrp devops /opt/company-app/logs
```

### 1.2.4 Verify Group Change

```bash
ls -ld /opt/company-app/logs
```

### 1.2.5 Output for 1.2.4

```txt
drwxr-xr-x+ 2 root devops 4096 Dec  4 12:13 /opt/company-app/logs
```

### 1.2.6 Adding `monitoring` group with `rx` permission

```bash
sudo setfacl -m g:monitoring:rx /opt/company-app/logs
sudo setfacl -d -m g:devops:rwx,g:monitoring:rx /opt/company-app/logs/
```

### 1.2.7 Verifying `monitoring` group is added with `rx` permission

```bash
getfacl /opt/company-app/logs
```

### 1.2.8 Output for 1.2.7

```txt
# file: logs/
# owner: root
# group: devops
# flags: -s-
user::rwx
group::r-x
group:monitoring:r-x
mask::rwx
other::---
default:user::rwx
default:group::r-x
default:group:devops:rwx
default:group:monitoring:r-x
default:mask::rwx
default:other::---
```

### 1.2.9 Setting Permission

```bash
sudo chmod 2770 /opt/company-app/logs
```

### 1.2.10 Verify Permissions for logs

```bash
ls -ld /opt/company-app/logs
```

### 1.2.11 Output for 1.2.10

```txt
drwxrws---+ 2 root devops 4096 Dec  4 12:13 logs/
```

## 1.3 Permissions for Backups Directory for each group

- **developers**: `none`
- **devops**: `rwx`
- **monitoring**: `none`

### 1.3.1 Check current permission

```bash
ls -ld /opt/company-app/backups
```

### 1.3.2 Output for 1.3.1

```txt
drwxr-xr-x 2 root root 4096 Dec  4 12:13 backups/
```

### 1.3.3 Change owner group to devops

```bash
sudo chgrp devops /opt/company-app/backups
```

### 1.3.4 Verify Group Change

```bash
ls -ld /opt/company-app/backups
```

### 1.3.5 Output for 1.3.4

```txt
drwxr-xr-x 2 root devops 4096 Dec  4 12:13 backups/
```

### 1.3.6 Setting Permission

```bash
sudo chmod 2770 /opt/company-app/backups
```

### 1.3.7 Verify Permissions for backups

```bash
ls -ld /opt/company-app/backups
```

### 1.3.8 Output for 1.3.9

```txt
drwxrws--- 2 root devops 4096 Dec  4 12:13 backups/
```

## 1.4 Permissions for Configuration Directory for each group

- **developers**: `none`
- **devops**: `rwx`
- **monitoring**: `none`

### 1.4.1 Check current permission

```bash
ls -ld /opt/company-app/configuration
```

### 1.4.2 Output for 1.4.1

```txt
drwxr-xr-x 2 root root 4096 Dec  4 12:13 configuration/
```

### 1.4.3 Change owner group to devops

```bash
sudo chgrp devops /opt/company-app/configuration
```

### 1.4.4 Verify Group Change

```bash
ls -ld /opt/company-app/configuration
```

### 1.4.5 Output for 1.4.4

```txt
drwxr-xr-x 2 root devops 4096 Dec  4 12:13 configuration/
```

### 1.4.6 Setting Permission

```bash
sudo chmod 2770 /opt/company-app/configuration
```

### 1.4.7 Verify Permissions for configurations

```bash
ls -ld /opt/company-app/configuration
```

### 1.4.8 Output for 1.4.9

```txt
drwxrws--- 2 root devops 4096 Dec  4 12:13 configuration/
```

## 1.5 Developer can't write in `application_files`

This issue occured because I was checking files using below command

```bash
ls -ld /opt/company-app/application_files
```

which says `developers` group has `rwx` access but when we use `acl` we must check permissions using below command

```bash
getfacl /opt/company-app/application_files
```

Output

```txt
# owner: root
# group: developers

user::rwx
group::r-x
group:devops:rwx
mask::rwx
other::---

default:user::rwx
default:group::r-x
default:group:developers:rwx
default:group:devops:rwx
default:mask::rwx
default:other::---
```

The current acl group has `r-x` permission but default has `rwx` permission.

### 1.5.1 Fix

```bash
sudo setfacl -m g:developers:rwx application_files/
```

## Task 1.6 Disk Space Investigation

### 1.6.1 Check disk usage

```bash
df -h
```

Root filesystem: 14 GB total, 2.2 GB used, 12 GB available (16%)

### 1.6.2 Identify the five largest directories

```bash
sudo du -xhd1 / 2>/dev/null | sort -hr | head -n 6
```

### 1.6.3 Output for 1.6.2

```txt
2.2G    /
1.7G    /usr
456M    /var
6.0M    /etc
88K     /home
72K     /tmp
```

`/usr` is the largest directory, containing installed applications and libraries. Investigating `/var`.

### 1.6.4 Investigate /var

```bash
sudo du -xhd1 /var 2>/dev/null | sort -hr
```

### 1.6.5 Output for 1.6.4

```txt
456M    /var
258M    /var/lib
154M    /var/cache
44M     /var/log
960K    /var/backups
56K     /var/tmp
```

Investigating cache and log directories for possible cleanup.

### 1.6.6 Investigating Package cache

```bash
sudo du -xhd1 /var/cache 2>/dev/null | sort -hr
sudo du -sh /var/cache/apt/archives
```

### 1.6.7 Output for 1.6.6

```txt
40M /var/cache
24M /var/cache/fwupd
7.8M /var/cache/swcatalog
4.8M /var/cache/debconf
2.0M /var/cache/man
1.6M /var/cache/apparmor
28K /var/cache/ldconfig
20K /var/cache/apt
8.0K /var/cache/snapd
8.0K /var/cache/app-info
8.0K /var/cache/PackageKit
4.0K /var/cache/private
4.0K /var/cache/pollinate
4.0K /var/cache/fwupdmgr
4.0K /var/cache/adduser
16K /var/cache/apt/archives
```

APT archives cache: 16 KB

### 1.6.8 Cleaning Download package cache

```bash
sudo apt clean
```

### 1.6.9 Investigating system logs

```bash
sudo du -ah /var/log | sort -hr | head -n 15
sudo journalctl --disk-usage
```

Results:

- Total log directory: 44 MB
- System journal: 42 MB

No significant log cleanup was necessary.

## 1.7 Identify High CPU and Memory Processes

### 1.7.1 Commands Used

```bash
# Identify top 5 CPU-consuming processes
ps aux --sort=-%cpu | head -6

# Identify top 5 memory-consuming processes
ps aux --sort=-%mem | head -6

# Check available RAM
free -h

# Check system load
uptime
```

### 1.7.2 Investigation

1. I have identified processes consuming the highest `CPU` and `memory`.
2. I have checked process names, users, `CPU` usage and `memory` usage.
3. Verified that the identified processes were legitimate Ubuntu system services.
4. Checked available RAM and system load to identify resource pressure.

### 1.7.3 Conclusion

No suspicious processes or unusual resource consumption were identified. The running processes were legitimate Ubuntu system services. Memory availability was approximately 1.5 GB, and system load was 0.00.

No process termination or cleanup was required.

## 1.8 Automatic Backup

### 1.8.1 Create the backup directory

```bash
sudo mkdir -p /var/backups/myapp
```

### 1.8.2 Create a backup script

```bash
sudo vim /usr/local/bin/backup-myapp.sh
```

### 1.8.3 Paste the script

```bash
#!/bin/bash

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
```

### 1.8.4 Check permission of the file

```bash
ls -l /usr/local/bin/backup-myapp.sh
```

### 1.8.5 Output for 1.8.4

```txt
-rw-r--r-- 1 root root 582 Dec  7 08:42 /usr/local/bin/backup-myapp.sh
```

### 1.8.6 Change permission

```bash
sudo chmod 700 /usr/local/bin/backup-myapp.sh
```

### 1.8.7 Check Permission

```bash
ls -l /usr/local/bin/backup-myapp.sh
```

### 1.8.8 Output for 1.8.7

```txt
-rwx------ 1 root root 582 Dec  7 08:42 /usr/local/bin/backup-myapp.sh
```

### 1.8.9 Run Locally

```bash
sudo /usr/local/bin/backup-myapp.sh
```

### 1.8.10 Output for 1.8.9

```txt
Backup completed: /var/backups/myapp/myapp-2026-12-07_08-52-14.tar.gz
```

### 1.8.11 Verify backup exists

```bash
sudo ls -lh /var/backups/myapp/
```

### 1.8.12 Output for 1.8.11

```txt
total 4.0K
-rw-r--r-- 1 root root 346 Dec  7 08:52 myapp-2026-12-07_08-52-14.tar.gz
```

### 1.8.12 Schedule automatic daily backups

```bash
sudo crontab -e
```

**Paste the below**:

```txt
0 1 * * * /usr/local/bin/backup-myapp.sh >> /var/log/myapp-backup.log 2>&1
```

This schedules a backup every day at `1:00 AM`.

### 1.8.13 Verify the job

```bash
sudo crontab -l
```

### 1.8.14 Application Recovery, listing backups

```bash
sudo ls -lh /var/backups/myapp/
```

### 1.8.15 Output for 1.8.14

```txt
-rw-r--r-- 1 root root 346 Dec  7 08:52 myapp-2026-12-07_08-52-14.tar.gz
```

### 1.8.16 Extract the backup into a temporary directory first

```bash
sudo mkdir -p /tmp/myapp-restore

sudo tar -xzf /var/backups/myapp/myapp-2026-12-07_08-52-14.tar.gz \
-C /tmp/myapp-restore
```

### 1.8.17 Replace the existing application directory

```bash
sudo mv /var/www/myapp /var/www/myapp-old
```

### 1.8.18 Restore the backupp

```bash
sudo cp -a /tmp/myapp-restore/myapp /var/www/myapp
```

### 1.8.19 Restart the nginx service

```bash
sudo systemctl reload nginx
```
