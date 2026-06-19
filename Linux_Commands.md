# Linux Commands Reference — o2h DevOps Assessment (Task 2)

---

## Command 1: `whoami` — Display Current User

```bash
whoami
```

**Explanation:** Prints the username of the currently logged-in user.

**Sample Output:**
```
ubuntu
```

**Real-World DevOps Use Case:**
- Verify you're not accidentally running scripts as `root`.
- In CI/CD pipelines, confirm which user is executing deployment scripts.
- Debug permission denied errors.

```bash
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

**Explanation:** Reports disk space usage of all mounted file systems. `-h` = human-readable (KB, MB, GB).

**Sample Output:**
```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        50G   18G   30G  38% /
tmpfs           2.0G     0  2.0G   0% /dev/shm
/dev/sdb1       100G   45G   55G  45% /data
```

**Real-World DevOps Use Case:**
- Monitor disk space before deploying large Docker images.
- Alert when disk usage exceeds 80%.
- Identify which partition is full when a service fails to write logs.

```bash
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

**Explanation:** Displays total, used, and free RAM and swap. `-m` = values in megabytes.

**Sample Output:**
```
              total        used        free      shared  buff/cache   available
Mem:           7982        2341        3201         102        2439        5241
Swap:          2047           0        2047
```

| Column     | Meaning                                    |
|------------|--------------------------------------------|
| total      | Total installed RAM                        |
| used       | Currently in use                           |
| free       | Completely unused                          |
| buff/cache | Used by OS for caching (reclaimable)       |
| available  | Actually available for new processes       |

**Real-World DevOps Use Case:**
- Check available memory before starting a memory-intensive service.
- Diagnose OOM (Out of Memory) errors that crash containers.
- Capacity planning for cloud VM sizing.

```bash
free -m | awk 'NR==2 {print "Available RAM: "$7" MB"}'
```

---

## Command 4: `find . -name "*.log"` — Find All Log Files

```bash
find . -name "*.log"
```

**Explanation:** Recursively searches for files matching the given name pattern from the current directory.

**Variations:**
```bash
find /var/log -name "*.log"          # Search in /var/log
find . -name "*.log" -mtime -7       # Modified in last 7 days
find . -name "*.log" -size +10M      # Larger than 10MB
find . -name "*.log" -delete         # Find and delete (use carefully)
find / -name "*.log" 2>/dev/null     # Suppress permission errors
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
- Find and archive old log files to free disk space.
- Audit log locations before setting up centralized logging (e.g., ELK Stack).

---

## Command 5: `mkdir backup` — Create a Backup Folder

```bash
mkdir backup
```

**Explanation:** Creates a new directory. `-p` creates nested directories and prevents errors if it already exists.

**Variations:**
```bash
mkdir backup
mkdir -p backup/2024/january
mkdir -m 755 backup
mkdir backup1 backup2 backup3
```

**Sample Output:**
```
(no output — Unix convention: silence = success)
```

**Real-World DevOps Use Case:**
- Create structured backup directories before database or config backups.
- Organize deployment artifacts by date/version in CI/CD pipelines.

```bash
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
mkdir -p backup/$TIMESTAMP
echo "Backup directory created: backup/$TIMESTAMP"
```

---

## Command 6: `tar -czvf backup.tar.gz project/` — Compress a Directory

```bash
tar -czvf backup.tar.gz project/
```

**Explanation:** Bundles and compresses a directory into a `.tar.gz` archive.

| Flag | Meaning                                   |
|------|-------------------------------------------|
| `-c` | Create a new archive                      |
| `-z` | Compress using gzip                       |
| `-v` | Verbose — print each file processed       |
| `-f` | Specifies the archive filename            |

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
tar -czvf backup.tar.gz project/        # Create
tar -xzvf backup.tar.gz                 # Extract
tar -xzvf backup.tar.gz -C /opt/        # Extract to specific directory
tar -tzvf backup.tar.gz                 # List contents without extracting
tar -cjvf backup.tar.bz2 project/       # Use bzip2 compression
```

**Real-World DevOps Use Case:**
- Package application code before transferring to a server via `scp`.
- Create compressed backups of configuration files or databases.
- Archive build artifacts in CI/CD pipelines.

```bash
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
mkdir -p backup
tar -czvf backup/project_${TIMESTAMP}.tar.gz project/
echo "Backup created: backup/project_${TIMESTAMP}.tar.gz"
```

---

## Additional Useful Commands

### Process Management
```bash
ps aux                    # List all running processes
ps aux | grep node        # Find node processes
kill -9 <PID>             # Force kill a process
top                       # Real-time process monitor
```

### Network
```bash
curl http://localhost:3000        # Test HTTP endpoint
netstat -tulnp                    # Show listening ports
ss -tulnp                         # Modern replacement for netstat
ping google.com                   # Test connectivity
```

### File Permissions
```bash
chmod 755 script.sh       # Set permissions
chmod +x script.sh        # Add execute permission
chown user:group file     # Change file owner
ls -la                    # List files with permissions
```

### System Information
```bash
uname -a                  # Kernel and OS info
uptime                    # System uptime
hostname                  # Machine hostname
cat /etc/os-release       # Linux distribution details
```

---

## Summary Table

| Command                         | Purpose              | DevOps Use Case                  |
|---------------------------------|----------------------|----------------------------------|
| `whoami`                        | Show current user    | Permission checks in scripts     |
| `df -h`                         | Disk usage           | Monitoring, alerting             |
| `free -m`                       | Memory usage         | Capacity planning, OOM debugging |
| `find . -name "*.log"`          | Find log files       | Log management, cleanup          |
| `mkdir backup`                  | Create directory     | Backup organization              |
| `tar -czvf backup.tar.gz dir/`  | Compress directory   | Backups, artifact packaging      |
