# o2h DevOps Fresher Assessment

A complete, production-quality solution demonstrating core DevOps fundamentals including Git workflows, Linux administration, Docker containerization, CI/CD pipelines, and troubleshooting.

**Candidate:** Your Name  
**Assessment:** o2h DevOps Fresher (2-Hour)  
**GitHub Repository:** `https://github.com/YOUR_USERNAME/o2h-devops-assessment`

---

## Project Overview

This project contains a simple **Node.js/Express** web application containerized with Docker, managed with Git, and deployed through a GitHub Actions CI/CD pipeline. It serves as a practical demonstration of essential DevOps skills.

The application exposes two endpoints:
- `GET /` — Returns `Hello from o2h DevOps Assessment`
- `GET /health` — Returns a JSON health status (used by CI/CD and monitoring tools)

---

## Folder Structure

```
o2h-devops-assessment/
│
├── .github/
│   └── workflows/
│       └── workflow.yml        ← GitHub Actions CI/CD pipeline
│
├── screenshots/                ← Evidence screenshots (docker build, run, browser)
│
├── README.md                   ← This file — project documentation
├── app.js                      ← Node.js Express web application
├── package.json                ← Node.js project metadata and dependencies
├── Dockerfile                  ← Container build instructions
├── .dockerignore               ← Files excluded from Docker build context
├── .gitignore                  ← Files excluded from Git tracking
│
├── Git_Commands.md             ← Task 1: Git & GitHub (step-by-step)
├── Linux_Commands.md           ← Task 2: Linux Administration commands
├── Troubleshooting.md          ← Task 5: Troubleshooting scenarios
└── script.sh                   ← Bonus: Bash backup script
```

---

## Technologies Used

| Technology     | Version     | Purpose                            |
|----------------|-------------|-------------------------------------|
| Node.js        | 18 LTS      | JavaScript runtime                  |
| Express.js     | 4.18.x      | Web framework                       |
| Docker         | 24+         | Containerization                    |
| GitHub Actions | —           | CI/CD automation                    |
| Git            | 2.x         | Version control                     |
| Ubuntu/Linux   | 22.04       | CI runner and server OS             |
| Bash           | 5.x         | Scripting                           |

---

## Prerequisites

Before running this project, ensure the following are installed:

- [Node.js 18+](https://nodejs.org/) — `node --version`
- [npm](https://www.npmjs.com/) — `npm --version`
- [Docker](https://docs.docker.com/get-docker/) — `docker --version`
- [Git](https://git-scm.com/) — `git --version`

---

## Installation

### Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
cd o2h-devops-assessment
```

### Install Node.js Dependencies

```bash
npm install
```

### Run Locally (without Docker)

```bash
npm start
# Server running at http://localhost:3000
```

---

## Git Commands

Complete Git workflow used in this project:

```bash
# 1. Initial setup
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

# 2. Initialize repository
git init
git add .
git commit -m "Initial commit: Add Node.js app with Dockerfile and project structure"

# 3. Create and work on feature branch
git checkout -b feature/homepage
# ... make changes ...
git add README.md
git commit -m "Feat: Update README with homepage feature documentation"

# 4. Merge back to main
git checkout main
git merge feature/homepage
git branch -d feature/homepage

# 5. Push to GitHub
git remote add origin https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
git push -u origin main
```

See [Git_Commands.md](./Git_Commands.md) for the full detailed walkthrough.

---

## Docker Commands

### Build the Docker Image

```bash
docker build -t o2h-app .
```

This reads the `Dockerfile` and builds an image named `o2h-app`.

### Run the Container

```bash
docker run -p 3000:3000 o2h-app
```

Maps host port 3000 → container port 3000. Access at `http://localhost:3000`.

### Run in Background (Detached Mode)

```bash
docker run -d --name o2h-app-container -p 3000:3000 o2h-app
```

### Useful Docker Management Commands

```bash
docker ps                             # List running containers
docker ps -a                          # List all containers (including stopped)
docker logs o2h-app-container         # View container logs
docker stop o2h-app-container         # Stop the container
docker rm o2h-app-container           # Remove the container
docker images                         # List all images
docker rmi o2h-app                    # Remove the image
docker exec -it o2h-app-container sh  # Get shell inside running container
```

---

## Running the Application

### Option 1: Local Node.js

```bash
npm install
npm start
```

Visit: `http://localhost:3000`

### Option 2: Docker

```bash
docker build -t o2h-app .
docker run -p 3000:3000 o2h-app
```

Visit: `http://localhost:3000`

### Expected Responses

**GET /**
```
Hello from o2h DevOps Assessment
```

**GET /health**
```json
{
  "status": "ok",
  "message": "Application is healthy"
}
```

---

## CI/CD Workflow

The GitHub Actions pipeline (`.github/workflows/workflow.yml`) runs automatically on every push to `main`.

### Pipeline Architecture

```
Developer pushes code to GitHub
            │
            ▼
┌───────────────────────────────────────────┐
│          GitHub Actions Trigger            │
│     (on: push to main branch)              │
└───────────────────┬───────────────────────┘
                    │
                    ▼
┌───────────────────────────────────────────┐
│         JOB 1: Build & Test                │
│  ┌─────────────────────────────────────┐  │
│  │ 1. Checkout code                    │  │
│  │ 2. Set up Node.js 18                │  │
│  │ 3. npm ci (install deps)            │  │
│  │ 4. npm test (run tests)             │  │
│  │ 5. node --check (syntax check)      │  │
│  └─────────────────────────────────────┘  │
└───────────────────┬───────────────────────┘
                    │ (only if tests pass)
                    ▼
┌───────────────────────────────────────────┐
│         JOB 2: Docker Build                │
│  ┌─────────────────────────────────────┐  │
│  │ 1. Set up Docker Buildx             │  │
│  │ 2. docker build -t o2h-app .        │  │
│  │ 3. docker run + health check test   │  │
│  └─────────────────────────────────────┘  │
└───────────────────┬───────────────────────┘
                    │ (only if Docker build passes)
                    ▼
┌───────────────────────────────────────────┐
│         JOB 3: Deploy (Simulated)          │
│  ┌─────────────────────────────────────┐  │
│  │ 1. Pull latest image                │  │
│  │ 2. Stop existing container          │  │
│  │ 3. Start new container              │  │
│  │ 4. Verify health endpoint           │  │
│  │ 5. Send deployment notification     │  │
│  └─────────────────────────────────────┘  │
└───────────────────────────────────────────┘
                    │
                    ▼
            ✅ Deployment Complete
```

### Setting Up the Pipeline

1. Copy `workflow.yml` to `.github/workflows/workflow.yml`
2. Push to GitHub
3. Go to your repo → **Actions** tab to see the pipeline run

---

## Troubleshooting Tips

| Issue | Quick Fix |
|-------|-----------|
| Port 3000 already in use | `kill $(lsof -t -i:3000)` or use a different port |
| Docker build fails | Check Dockerfile syntax; run `docker build --no-cache` |
| Container exits immediately | Run `docker logs $(docker ps -lq)` to see errors |
| App not accessible on server | Check firewall: `ufw allow 3000/tcp` |
| Permission denied on script.sh | Run `chmod +x script.sh` first |
| npm install fails | Delete `node_modules/` and run `npm install` again |

See [Troubleshooting.md](./Troubleshooting.md) for detailed scenario walkthroughs.

---

## Bonus: Bash Script

The `script.sh` file automates backing up `.txt` files:

```bash
# Make the script executable
chmod +x script.sh

# Run the script
bash script.sh
# or:
./script.sh
```

**Expected Output:**
```
=========================================
   o2h DevOps Assessment — Backup Script
=========================================
Starting backup process...

[1/3] Created backup folder: backup
[2/3] Copying .txt files to backup/...

    Copied: notes.txt → backup/notes.txt
    Copied: hello.txt → backup/hello.txt

[3/3] Backup summary:
    Source directory : /path/to/project
    Backup directory : /path/to/project/backup
    Files backed up  : 2 .txt file(s)

=========================================
   Backup completed successfully!
=========================================
```

---

## Future Improvements

Given more time, the following enhancements would be implemented:

1. **Multi-stage Docker builds** — Separate build and runtime stages for even smaller images
2. **Docker Compose** — Define multi-container setups (app + database) declaratively
3. **Automated tests** — Replace `echo "Running tests"` with Jest unit and integration tests
4. **Docker Hub push** — Publish image to a registry in the CI/CD pipeline
5. **Environment-based config** — Use `.env` files and `dotenv` package for config management
6. **NGINX reverse proxy** — Sit in front of Node.js for SSL termination and load balancing
7. **Monitoring** — Add Prometheus metrics endpoint and Grafana dashboard
8. **Secrets management** — Use GitHub Secrets or HashiCorp Vault for credentials
9. **Semantic versioning** — Tag Docker images with version numbers (`1.0.0`) not just `latest`
10. **Branch protection rules** — Require PR reviews and passing CI before merging to `main`

---

## Assessment Task Reference

| Task | Description | Marks | File |
|------|-------------|-------|------|
| Task 1 | Git & GitHub | 20 | `Git_Commands.md` |
| Task 2 | Linux Administration | 15 | `Linux_Commands.md` |
| Task 3 | Dockerization | 30 | `Dockerfile`, `app.js`, `package.json` |
| Task 4 | CI/CD Pipeline | 20 | `workflow.yml` |
| Task 5 | Troubleshooting | 15 | `Troubleshooting.md` |
| Bonus | Bash Script | 10 | `script.sh` |
| **Total** | | **110** | |

---

*Solution prepared for o2h DevOps Fresher Assessment — demonstrating industry best practices suitable for production environments.*
