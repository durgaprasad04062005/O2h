# Task 5 — Troubleshooting Scenarios (15 Marks)

---

## Scenario 1: Docker Container Exits Immediately After Startup

### Possible Reasons

| # | Reason | Explanation |
|---|--------|-------------|
| 1 | Application crashes on start | Runtime error or uncaught exception causes Node.js to exit |
| 2 | Missing environment variables | App expects `DB_URL` or `API_KEY` but they aren't set |
| 3 | Port already in use | Another process occupies port 3000 on the host |
| 4 | Wrong CMD in Dockerfile | e.g., typo `CMD ["npm", "starts"]` — command not found |
| 5 | Missing dependencies | `node_modules` not installed during build |
| 6 | Incorrect file path | `CMD ["node", "server.js"]` but file is `app.js` |
| 7 | Permission denied | App tries to write to a read-only location |
| 8 | Out of memory | Container hits memory limit and gets OOMKilled |

---

### Debugging Steps

**Step 1: Run without detached mode to see live output**
```bash
docker run -p 3000:3000 o2h-app
```

**Step 2: Check container logs**
```bash
docker logs $(docker ps -lq)
docker logs o2h-app
docker logs -f o2h-app
docker logs --tail=50 --timestamps o2h-app
```

Common errors in logs:
```
Error: Cannot find module 'express'    ← Missing dependency
Error: EADDRINUSE :::3000              ← Port in use
Error: ENOENT: no such file or dir     ← Wrong file path in CMD
UnhandledPromiseRejectionWarning       ← Async error not caught
```

**Step 3: Check exit code**
```bash
docker ps -a
```

| Exit Code | Meaning |
|-----------|---------|
| 0         | Clean exit |
| 1         | Application error |
| 137       | Killed (OOM or `docker kill`) |
| 139       | Segmentation fault |
| 143       | Graceful shutdown (SIGTERM) |

**Step 4: Get an interactive shell inside the container**
```bash
docker run -it --entrypoint /bin/sh o2h-app
# Then manually test:
ls -la
node app.js
ls node_modules/
```

**Step 5: Inspect the image**
```bash
docker inspect o2h-app
docker history o2h-app
```

**Step 6: Rebuild without cache**
```bash
docker build --no-cache -t o2h-app .
```

---

### Best Practices to Prevent This

1. Add a health check in your Dockerfile:
   ```dockerfile
   HEALTHCHECK --interval=30s --timeout=3s \
     CMD curl -f http://localhost:3000/health || exit 1
   ```

2. Use specific image tags — `node:18-alpine` not `node:latest`.

3. Test the image locally before pushing to CI/CD.

4. Add error handling in Node.js:
   ```js
   process.on('uncaughtException', (err) => {
     console.error('Uncaught Exception:', err);
     process.exit(1);
   });
   ```

5. Set a restart policy for production:
   ```bash
   docker run --restart=unless-stopped -p 3000:3000 o2h-app
   ```

---

## Scenario 2: Application Works Locally but Not on the Server

### Step-by-Step Investigation

**Step 1: Confirm the app is running**
```bash
ps aux | grep node
docker ps
docker ps -a
docker logs <container_name>
journalctl -u your-app -n 50
```

**Step 2: Check port binding**
```bash
netstat -tulnp
ss -tulnp
netstat -tulnp | grep 3000
```

`0.0.0.0:3000` = accessible externally ✅  
`127.0.0.1:3000` = localhost only ❌

Fix in Node.js:
```js
// Wrong
app.listen(3000);

// Correct
app.listen(3000, '0.0.0.0');
```

**Step 3: Check firewall**
```bash
sudo ufw status
sudo ufw allow 3000/tcp
sudo ufw reload

# CentOS/RHEL
sudo firewall-cmd --list-all
sudo firewall-cmd --permanent --add-port=3000/tcp
sudo firewall-cmd --reload
```

For cloud VMs: check AWS Security Groups / GCP Firewall Rules / Azure NSG inbound rules.

**Step 4: Test network connectivity**
```bash
curl http://localhost:3000
curl http://<SERVER_IP>:3000
ping <SERVER_IP>
nc -zv <SERVER_IP> 3000
```

**Step 5: Check environment variables**
```bash
printenv
echo $NODE_ENV
echo $PORT
docker exec <container_name> printenv
```

Common issues:
- `DATABASE_URL` points to `localhost` — inside Docker, `localhost` is the container itself, not the host.
- `PORT` not set — app defaults to 3000 but server expects port 80.

**Step 6: Check Docker port mapping**
```bash
docker ps
# Correct:  0.0.0.0:3000->3000/tcp
# Wrong:    3000/tcp  (not published to host)

docker inspect <container_name> | grep -A 20 "NetworkSettings"
docker run -d -p 0.0.0.0:3000:3000 o2h-app
```

**Step 7: Check system resources**
```bash
free -m
df -h
top
uptime
```

**Step 8: Check logs**
```bash
sudo tail -f /var/log/syslog
sudo dmesg | tail -30
docker logs -f --tail=100 <container_name>
```

---

### Summary Checklist

```
✅ Application is running?          → ps aux | grep node
✅ Bound to correct interface?      → 0.0.0.0, not 127.0.0.1
✅ Port open in firewall?           → ufw status
✅ Cloud security group allows it?  → Check cloud console
✅ Environment variables are set?   → printenv
✅ Docker port mapping correct?     → docker ps
✅ Enough memory/disk?              → free -m / df -h
✅ Logs show errors?                → docker logs / journalctl
```

---

### Interview-Style Answer

> "First I'd check whether the process is running with `ps aux | grep node` or `docker ps`. Then I'd verify it's bound to `0.0.0.0` and not just `localhost` using `netstat -tulnp`. Next, I'd check firewall rules with `ufw status` and cloud security groups. Then I'd compare environment variables between local and server using `printenv` or `docker exec`. Finally, I'd review application logs with `docker logs` or `journalctl` to catch any startup errors."
