# o2h DevOps Fresher Assessment

**Candidate:** Your Name  
**Assessment:** o2h DevOps Fresher (2-Hour)  
**GitHub Repository:** `https://github.com/YOUR_USERNAME/o2h-devops-assessment`

---

## Project Overview

A simple Node.js/Express web application containerized with Docker, managed with Git, and deployed via a GitHub Actions CI/CD pipeline.

**Endpoints:**
- `GET /` — Returns `Hello from o2h DevOps Assessment`
- `GET /health` — Returns JSON health status

---

## Folder Structure

```
o2h-devops-assessment/
├── .github/workflows/workflow.yml
├── screenshots/
├── README.md
├── app.js
├── package.json
├── Dockerfile
├── .dockerignore
├── .gitignore
├── Git_Commands.md
├── Linux_Commands.md
├── Troubleshooting.md
└── script.sh
```

---

## Technologies Used

| Technology     | Version  | Purpose              |
|----------------|----------|----------------------|
| Node.js        | 18 LTS   | JavaScript runtime   |
| Express.js     | 4.18.x   | Web framework        |
| Docker         | 24+      | Containerization     |
| GitHub Actions | —        | CI/CD automation     |
| Git            | 2.x      | Version control      |
| Bash           | 5.x      | Scripting            |

---

## Prerequisites

- [Node.js 18+](https://nodejs.org/) — `node --version`
- [npm](https://www.npmjs.com/) — `npm --version`
- [Docker](https://docs.docker.com/get-docker/) — `docker --version`
- [Git](https://git-scm.com/) — `git --version`

---

## Installation

```bash
git clone https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
cd o2h-devops-assessment
npm install
```

---

## Git Commands

```bash
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

git init
git add .
git commit -m "Initial commit: Add Node.js app with Dockerfile and project structure"

git checkout -b feature/homepage
git add README.md
git commit -m "Feat: Update README with homepage feature documentation"

git checkout main
git merge feature/homepage
git branch -d feature/homepage

git remote add origin https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
git push -u origin main
```

See [Git_Commands.md](./Git_Commands.md) for the full walkthrough.

---

## Docker Commands

```bash
# Build the image
docker build -t o2h-app .

# Run the container
docker run -p 3000:3000 o2h-app

# Run in background
docker run -d --name o2h-app-container -p 3000:3000 o2h-app

# Useful commands
docker ps
docker ps -a
docker logs o2h-app-container
docker stop o2h-app-container
docker rm o2h-app-container
docker exec -it o2h-app-container sh
```

---

## Running the Application

**Local Node.js:**
```bash
npm start
```

**Docker:**
```bash
docker build -t o2h-app .
docker run -p 3000:3000 o2h-app
```

Visit: `http://localhost:3000`

---

## CI/CD Workflow

Pipeline runs on every push to `main`:

```
Push to GitHub
      │
      ▼
Job 1: Build & Test
  - Checkout code
  - Set up Node.js 18
  - npm ci
  - npm test
  - node --check app.js
      │ (passes)
      ▼
Job 2: Docker Build
  - docker build
  - Run container + health check
      │ (passes)
      ▼
Job 3: Deploy (Simulated)
  - Stop old container
  - Start new container
  - Notify
```

Setup: copy `workflow.yml` to `.github/workflows/workflow.yml`, push to GitHub, then check the **Actions** tab.

---

## Troubleshooting Tips

| Issue | Fix |
|-------|-----|
| Port 3000 in use | `kill $(lsof -t -i:3000)` |
| Docker build fails | `docker build --no-cache -t o2h-app .` |
| Container exits immediately | `docker logs $(docker ps -lq)` |
| App not accessible on server | `sudo ufw allow 3000/tcp` |
| Permission denied on script.sh | `chmod +x script.sh` |
| npm install fails | Delete `node_modules/` and re-run `npm install` |

See [Troubleshooting.md](./Troubleshooting.md) for detailed walkthroughs.

---

## Bonus: Bash Script

```bash
chmod +x script.sh
bash script.sh
```

---

## Future Improvements

1. Multi-stage Docker builds for smaller images
2. Docker Compose for multi-container setups
3. Jest unit and integration tests
4. Docker Hub push in CI/CD
5. `.env` + `dotenv` for environment config
6. NGINX reverse proxy for SSL termination
7. Prometheus + Grafana monitoring
8. GitHub Secrets for credentials management
9. Semantic versioning for Docker image tags
10. Branch protection rules requiring PR reviews

---

## Assessment Task Reference

| Task   | Description          | Marks | File                           |
|--------|----------------------|-------|--------------------------------|
| Task 1 | Git & GitHub         | 20    | `Git_Commands.md`              |
| Task 2 | Linux Administration | 15    | `Linux_Commands.md`            |
| Task 3 | Dockerization        | 30    | `Dockerfile`, `app.js`         |
| Task 4 | CI/CD Pipeline       | 20    | `.github/workflows/workflow.yml` |
| Task 5 | Troubleshooting      | 15    | `Troubleshooting.md`           |
| Bonus  | Bash Script          | 10    | `script.sh`                    |
| **Total** |                   | **110** |                              |
