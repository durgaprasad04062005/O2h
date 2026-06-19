# Task 5 — Troubleshooting Scenarios (15 Marks)

---

## Scenario 1: Docker Container Exits Immediately After Startup

### The Problem

You run:
```bash
docker run -p 3000:3000 o2h-app
```

And the container stops almost instantly. No application is accessible.

---

### Possible Reasons

| # | Reason | Explanation |
|---|--------|-------------|
| 1 | **Application crashes on start** | A runtime error (uncaught exception, missing module) causes Node.js to exit with a non-zero code |
| 2 | **Missing environment variables** | App expects `DB_URL` or `API_KEY` but they aren't set, causing crash |
| 3 | **Port already in use** | Another process occupies port 3000 on the host |
| 4 | **Wrong CMD in Dockerfile** | e.g., `CMD ["npm", "starts"]` — typo causes command not found |
| 5 | **Missing dependencies** | `node_modules` not present or `npm install` wasn't run during build |
| 6 | **Incorrect file path** | `CMD ["node", "server.js"]` but the file is actually `app.js` |
| 7 | **Permission denied** | App tries to write to a read-only file system location |
| 8 | **Out of memory** | Container hits memory limit and gets killed by the OS (OOMKilled) |

---

### Debugging Steps (Step-by-Step)

#### Step 1: Run the container in the foreground to see output

```bash
# Run without -d (detached) flag — output is printed directly to terminal
docker run -p 3000:3000 o2h-app
```

**Why:** Attaching to the container shows live stdout/stderr output including crash messages.

---

#### Step 2: Check container logs

```bash
# Show logs from the most recently run container
docker logs $(docker ps -lq)

# Or by container name/ID
docker logs o2h-app

# Follow logs in real-time (like tail -f)
docker logs -f o2h-app

# Show last 50 lines with timestamps
docker logs --tail=50 --timestamps o2h-app
```

**What to look for in logs:**
```
Error: Cannot find module 'express'   ← Missing dependency
Error: EADDRINUSE :::3000             ← Port in use
Error: ENOENT: no such file or dir    ← Wrong file path in CMD
UnhandledPromiseRejectionWarning      ← Async error not caught
```

---

#### Step 3: Check exit code

```bash
# List all containers including stopped ones
docker ps -a

# Sample output:
# CONTAINER ID  IMAGE    COMMAND          CREATED    STATUS                    PORTS  NAMES
# a1b2c3d4e5f6  o2h-app  "node app.js"   2 min ago  Exited (1) 2 minutes ago         o2h-app
#                                                     ↑ exit code 1 = error
#                                                     exit code 0 = clean exit (app finished)
#                                                     exit code 137 = killed (OOM or docker stop)
```

**Exit Code Reference:**
| Code | Meaning |
|------|---------|
| 0    | Success / clean exit |
| 1    | Application error |
| 2    | Misuse of shell command |
| 137  | Killed by signal (OOM or `docker kill`) |
| 139  | Segmentation fault |
| 143  | Graceful shutdown (SIGTERM) |

---

#### Step 4: Run container with interactive shell to investigate

```bash
# Override the CMD with /bin/sh to get a shell inside the container
# This starts the container without running the app
docker run -it --entrypoint /bin/sh o2h-app

# Once inside, manually test:
ls -la                    # Check files exist
node app.js               # Try running the app manually
node --version            # Check Node.js version
cat package.json          # Verify dependencies listed
ls node_modules/          # Check if modules are installed
```

---

#### Step 5: Inspect the Docker image

```bash
# Show image details including the CMD and environment
docker inspect o2h-app

# Check image layers and build history
docker history o2h-app
```

---

#### Step 6: Rebuild the image from scratch (no cache)

```bash
# Force a clean rebuild — ignores all cached layers
docker build --no-cache -t o2h-app .
```

---

### Summary of Fix Commands

```bash
# 1. View logs
docker logs $(docker ps -lq)

# 2. Check all containers
docker ps -a

# 3. Get interactive shell
docker run -it --entrypoint /bin/sh o2h-app

# 4. Rebuild clean
docker build --no-cache -t o2h-app .

# 5. Run with environment variable
docker run -e NODE_ENV=production -p 3000:3000 o2h-app
```

---

### Best Practices to Prevent This

1. **Always add a health check** in your Dockerfile:
   ```dockerfile
   HEALTHCHECK --interval=30s --timeout=3s \
     CMD curl -f http://localhost:3000/health || exit 1
   ```

2. **Use specific base image tags** — `node:18-alpine` not `node:latest` (latest can change)

3. **Test the image locally** before pushing to CI/CD

4. **Add proper error handling** in your Node.js app:
   ```js
   process.on('uncaughtException', (err) => {
     console.error('Uncaught Exception:', err);
     process.exit(1);
   });
   ```

5. **Set restart policies** for production:
   ```bash
   docker run --restart=unless-stopped -p 3000:3000 o2h-app
   ```

---
---

## Scenario 2: Application Works Locally but Not on the Server

### The Problem

The app runs fine on your laptop (`localhost:3000`), but when deployed to a remote server, it's not accessible or returns errors.

---

### What Would You Check? (Step-by-Step Investigation)

---

#### Step 1: Confirm the Application Is Actually Running

```bash
# Check if Node.js process is running
ps aux | grep node

# If using Docker, check container status
docker ps
docker ps -a    # Include stopped containers

# Check application logs
journalctl -u your-app -n 50      # If using systemd service
docker logs <container_name>       # If using Docker
```

---

#### Step 2: Check Port Availability and Binding

```bash
# Check which processes are listening on which ports
netstat -tulnp
# or modern alternative:
ss -tulnp

# Check specifically for port 3000
netstat -tulnp | grep 3000
ss -tulnp | grep :3000

# Sample output (healthy):
# tcp  0  0  0.0.0.0:3000  0.0.0.0:*  LISTEN  1234/node
#             ↑ 0.0.0.0 means listening on ALL interfaces (accessible externally)
#             127.0.0.1 means ONLY localhost (NOT accessible externally — common mistake!)
```

**Common mistake:** App is bound to `127.0.0.1:3000` (localhost only) instead of `0.0.0.0:3000` (all interfaces).

**Fix in Node.js:**
```js
// Wrong — only accessible from localhost
app.listen(3000);

// Correct — accessible from all network interfaces
app.listen(3000, '0.0.0.0');
```

---

#### Step 3: Firewall Checks

```bash
# Check firewall status (Ubuntu/Debian — UFW)
sudo ufw status

# If port 3000 is not listed as allowed:
sudo ufw allow 3000/tcp
sudo ufw reload

# Check firewall status (CentOS/RHEL — firewalld)
sudo firewall-cmd --list-all
sudo firewall-cmd --permanent --add-port=3000/tcp
sudo firewall-cmd --reload

# Check iptables rules directly
sudo iptables -L -n | grep 3000
```

**Cloud-specific:** If running on AWS, GCP, or Azure:
- AWS: Check **Security Group** inbound rules — port 3000 must be open
- GCP: Check **Firewall Rules** in VPC settings
- Azure: Check **Network Security Group** inbound rules

---

#### Step 4: Network Connectivity Test

```bash
# From the server itself — test if app responds locally
curl http://localhost:3000
curl http://127.0.0.1:3000
curl http://0.0.0.0:3000

# From your local machine — test remote server
curl http://<SERVER_IP>:3000
ping <SERVER_IP>

# Test port connectivity
telnet <SERVER_IP> 3000
# or (if telnet not installed):
nc -zv <SERVER_IP> 3000

# Trace network route
traceroute <SERVER_IP>
```

---

#### Step 5: Check Environment Variables

```bash
# Print all environment variables in current shell
printenv

# Check a specific variable
echo $NODE_ENV
echo $DATABASE_URL
echo $PORT

# If using Docker, check env inside container
docker exec <container_name> printenv

# Check if .env file exists and is populated
cat .env        # WARNING: avoid echoing secrets in logs/screenshots
ls -la | grep .env
```

**Common issues:**
- `DATABASE_URL` points to `localhost` — but inside a Docker container, `localhost` is the container itself, not the host machine. Use the host IP or Docker network name instead.
- `PORT` variable not set — app defaults to 3000 but your server expects port 80.
- `NODE_ENV=production` not set — app may behave differently in development mode.

---

#### Step 6: Docker-Specific Checks

```bash
# Verify port mapping is correct
docker ps
# Look for: 0.0.0.0:3000->3000/tcp  (correct)
# Not:      3000/tcp                 (port not published to host)

# Inspect container network settings
docker inspect <container_name> | grep -A 20 "NetworkSettings"

# Check container can reach external services
docker exec <container_name> curl http://google.com

# Check Docker network
docker network ls
docker network inspect bridge

# Re-run with explicit port binding
docker run -d -p 0.0.0.0:3000:3000 o2h-app
```

---

#### Step 7: Check System Resources

```bash
# Memory — out of memory can cause silent failures
free -m

# Disk space — full disk stops file writes and logging
df -h

# CPU load
top
uptime

# Open file descriptors (relevant for high-traffic apps)
ulimit -n
```

---

#### Step 8: Check Application and System Logs

```bash
# System logs (general)
sudo tail -f /var/log/syslog          # Ubuntu/Debian
sudo tail -f /var/log/messages        # CentOS/RHEL

# Kernel messages (OOM kills, hardware errors)
sudo dmesg | tail -30

# Docker container logs
docker logs -f --tail=100 <container_name>

# Application-specific logs
tail -f /var/log/app/error.log
```

---

### Summary Checklist

```
✅ Application is running?           → ps aux | grep node
✅ Bound to correct interface?       → 0.0.0.0, not 127.0.0.1
✅ Port is open in firewall?         → ufw status / firewall-cmd
✅ Cloud security group allows it?   → Check AWS/GCP/Azure console
✅ Environment variables are set?    → printenv / docker exec printenv
✅ Docker port mapping correct?      → docker ps (check 0.0.0.0:3000->3000)
✅ Enough memory/disk?               → free -m / df -h
✅ Logs show any errors?             → docker logs / journalctl
```

---

### Interview-Style Answer Summary

> "The first thing I'd do is check whether the application process is even running using `ps aux | grep node` or `docker ps`. Then I'd verify it's bound to `0.0.0.0` and not just `localhost` using `netstat -tulnp`. Next, I'd check firewall rules with `ufw status` and ensure the port is open. I'd also check cloud security groups if it's on a cloud VM. Then I'd compare environment variables between local and server using `printenv` or `docker exec`. Finally, I'd review application logs for any startup errors with `docker logs` or `journalctl`."
