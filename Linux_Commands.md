# Linux Commands Reference — o2h DevOps Assessment
# Task 2: Linux Administration (15 Marks)

---

## Overview

Linux is the backbone of DevOps. Every server, container, and CI/CD runner runs on Linux.
This document covers essential Linux commands every DevOps engineer uses daily.

---

## Command 1: `whoami` — Display Current User

```bash
whoami
```

**Explanation:**
Prints the username of the currently logged-in user. The shell resolves the current user's UID and maps it to the username stored in `/etc/passwd`.

**Sample Output:**
```
ubuntu
```
or on a local machine:
```
john
```

**Real-World DevOps Use Case:**
- Verify you're not accidentally running scripts as `root` (which is dangerous).
- In CI/CD pipelines, confirm which user is executing deployment scripts.
- Debug permission denied errors — often caused by running as the wrong user.

```bash
# Check if running as root before executing privileged commands
if [ "$(whoami)" != "root" ]; then
  echo "Please run as root"
  exit 1
fi
```

---

## Command 2: `df -h` — Show Disk Usage

```bash
df -h
```

**Explanation:**
`df` stands for **disk free**. It reports the disk space usage of all mounted file systems.
- `-h` flag = human-readable format (shows KB, MB, GB instead of raw bytes).

**Sample Output:**
```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   18G   30G  38% /
tmpfs           2.0G     0  2.0G   0% /dev/shm
/dev/sdb1       100G   45G   55G  45% /data
```

**Real-World DevOps Use Case:**
- Monitor disk space before deploying large Docker images.
- Set up alerts when disk usage exceeds 80% (a common threshold).
- Identify which partition is full when a service fails to write logs.

```bash
# Alert if disk usage exceeds 80%
USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
if [ "$USAGE" -gt 80 ]; then
  echo "WARNING: Disk usage is at ${USAGE}%"
fi
```

---

## Command 3: `free -m` — Show Memory Usage

```bash
free -m
```

**Explanation:**
Displays the total, used, and free RAM and swap memory.
- `-m` flag = display values in **megabytes**.
- Other flags: `-g` (gigabytes), `-k` (kilobytes), `-h` (human-readable).

**Sample Output:**
```
              total        used        free      shared  buff/cache   available
Mem:           7982        2341        3201         102        2439        5241
Swap:          2047           0        2047
```

**Columns Explained:**
| Column     | Meaning                                              |
|------------|------------------------------------------------------|
| total      | Total installed RAM                                  |
| used       | Currently in use                                     |
| free       | Completely unused                                    |
| buff/cache | Used by OS for caching (reclaimable)                 |
| available  | Memory actually available for new processes          |

**Real-World DevOps Use Case:**
- Check available memory before starting a memory-intensive service (e.g., Elasticsearch).
- Diagnose OOM (Out of Memory) errors that crash containers.
- Capacity planning for cloud VM sizing.

```bash
# Get available memory in MB
free -m | awk 'NR==2 {print "Available RAM: "$7" MB"}'
```

---

## Command 4: `find . -name "*.log"` — Find All Log Files

```bash
find . -name "*.log"
```

**Explanation:**
`find` recursively searches for files and directories matching specified criteria.
- `.` = search starting from the current directory.
- `-name "*.log"` = match files whose names end with `.log`.
- `*` is a wildcard that matches any characters.

**Variations:**
```bash
find /var/log -name "*.log"          # Search in /var/log directory
find . -name "*.log" -mtime -7       # Log files modified in last 7 days
find . -name "*.log" -size +10M      # Log files larger than 10MB
find . -name "*.log" -delete         # Find and delete all log files (use carefully!)
find / -name "*.log" 2>/dev/null     # Suppress permission denied errors
```

**Sample Output:**
```
./logs/app.log
./logs/error.log
./nginx/access.log
./nginx/error.log
```

**Real-World DevOps Use Case:**
- Locate application logs for debugging in production.
- Find and archive or delete old log files to free disk space.
- Audit log file locations before setting up a centralized log management tool (e.g., ELK Stack).

---

## Command 5: `mkdir backup` — Create a Backup Folder

```bash
mkdir backup
```

**Explanation:**
`mkdir` stands for **make directory**. Creates a new directory with the given name.

**Variations:**
```bash
mkdir backup                          # Create single directory
mkdir -p backup/2024/january          # Create nested directories (-p = parents)
mkdir -m 755 backup                   # Create with specific permissions
mkdir backup1 backup2 backup3         # Create multiple directories at once
```

**Sample Output:**
```
(no output on success — Unix convention: silence = success)
```

Verify it was created:
```bash
ls -la | grep backup
# drwxr-xr-x 2 ubuntu ubuntu 4096 Jan 15 10:30 backup
```

**Real-World DevOps Use Case:**
- Create structured backup directories before database or config backups.
- Organize deployment artifacts by date/version in CI/CD pipelines.
- Create log rotation directories for archiving old logs.

```bash
# Create a timestamped backup directory
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
mkdir -p backup/$TIMESTAMP
echo "Backup directory created: backup/$TIMESTAMP"
```

---

## Command 6: `tar -czvf backup.tar.gz project/` — Compress a Directory

```bash
tar -czvf backup.tar.gz project/
```

**Explanation:**
`tar` stands for **Tape Archive**. It bundles multiple files/directories into a single archive file.

**Flag Breakdown:**
| Flag | Meaning                                              |
|------|------------------------------------------------------|
| `-c` | **Create** a new archive                             |
| `-z` | Compress using **gzip** (produces .tar.gz)           |
| `-v` | **Verbose** — print each file being processed        |
| `-f` | Specifies the **filename** of the archive            |

**Sample Output:**
```
project/
project/app.js
project/package.json
project/Dockerfile
project/README.md
```

**Useful Variations:**
```bash
# Create archive
tar -czvf backup.tar.gz project/

# Extract archive
tar -xzvf backup.tar.gz

# Extract to specific directory
tar -xzvf backup.tar.gz -C /opt/

# List contents without extracting
tar -tzvf backup.tar.gz

# Use bzip2 compression (smaller but slower)
tar -cjvf backup.tar.bz2 project/
```

**Real-World DevOps Use Case:**
- Package application code before transferring to a server via `scp`.
- Create compressed backups of configuration files or databases.
- Archive build artifacts in CI/CD pipelines.

```bash
# Full backup workflow example
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
mkdir -p backup
tar -czvf backup/project_${TIMESTAMP}.tar.gz project/
echo "Backup created: backup/project_${TIMESTAMP}.tar.gz"
```

---

## Additional Useful DevOps Linux Commands

### Process Management
```bash
ps aux                    # List all running processes
ps aux | grep node        # Find processes containing "node"
kill -9 <PID>             # Force kill a process by PID
top                       # Real-time process monitor
htop                      # Interactive process viewer (if installed)
```

### Network
```bash
curl http://localhost:3000        # Test HTTP endpoint
wget http://example.com/file.zip  # Download a file
netstat -tulnp                    # Show listening ports
ss -tulnp                         # Modern replacement for netstat
ping google.com                   # Test connectivity
```

### File Permissions
```bash
chmod 755 script.sh       # Make file executable
chmod +x script.sh        # Add execute permission
chown user:group file     # Change file owner
ls -la                    # List files with permissions
```

### System Information
```bash
uname -a                  # Kernel and OS info
uptime                    # How long the system has been running
hostname                  # Display machine hostname
cat /etc/os-release       # Linux distribution details
```

---

## Summary Table

| Command                        | Purpose                     | DevOps Use Case                    |
|-------------------------------|-----------------------------|------------------------------------|
| `whoami`                      | Show current user           | Permission checks in scripts       |
| `df -h`                       | Disk usage                  | Monitoring, alerting               |
| `free -m`                     | Memory usage                | Capacity planning, OOM debugging   |
| `find . -name "*.log"`        | Find log files              | Log management, cleanup            |
| `mkdir backup`                | Create directory            | Backup organization                |
| `tar -czvf backup.tar.gz dir/`| Compress directory          | Backups, artifact packaging        |
