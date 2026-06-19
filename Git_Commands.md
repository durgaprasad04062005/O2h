# Task 1 — Git & GitHub (20 Marks)
# Complete Step-by-Step Git Workflow

---

## What is Git?

Git is a **distributed version control system** that tracks changes to files over time.
It allows teams to collaborate, review history, revert mistakes, and work on features in isolation.

> Think of Git as "save points" in a video game — you can always go back to a previous save.

---

## Step-by-Step Git Commands

### Phase 1: Initial Setup (One-time, on a new machine)

```bash
# Configure your identity — this appears in every commit you make
git config --global user.name "Your Full Name"
git config --global user.email "your-email@example.com"

# Verify configuration
git config --list

# Set default branch name to 'main' (modern convention replacing 'master')
git config --global init.defaultBranch main
```

**Why it matters:** Git attaches your name and email to every commit.
This is how teams know who made which change.

---

### Phase 2: Initialize the Repository

```bash
# Navigate to your project folder
cd o2h-devops-assessment

# Initialize Git — creates a hidden .git folder that tracks everything
git init
```

**What `git init` does:**
- Creates a `.git/` directory in your project
- This folder contains all history, branches, and configuration
- Without it, Git doesn't know your folder is a repository

**Expected Output:**
```
Initialized empty Git repository in /path/to/o2h-devops-assessment/.git/
```

---

### Phase 3: Check Status and Stage Files

```bash
# See which files are tracked, modified, or untracked
git status
```

**Sample Output:**
```
On branch main

No commits yet

Untracked files:
  (use "git add <file>..." to include in what will be committed)
    README.md
    app.js
    package.json
    Dockerfile
    Linux_Commands.md
    script.sh

nothing added to commit but untracked files present
```

```bash
# Stage ALL files — adds them to the "staging area" (ready to commit)
git add .

# Or stage specific files individually
git add README.md
git add app.js Dockerfile package.json
```

**The 3 States of a File in Git:**
```
Working Directory  →  Staging Area  →  Repository (History)
  (you edit here)      (git add)          (git commit)
```

---

### Phase 4: Make the First Commit

```bash
# Commit staged files with a descriptive message
git commit -m "Initial commit: Add Node.js app with Dockerfile and project structure"
```

**What makes a GOOD commit message?**

| ❌ Bad                   | ✅ Good                                              |
|--------------------------|------------------------------------------------------|
| "fix"                   | "Fix: Resolve port conflict in Docker configuration" |
| "update stuff"          | "Update: Add health check endpoint to app.js"        |
| "asdf"                  | "Feat: Add Express.js web server with GET routes"    |
| "done"                  | "Chore: Update .gitignore to exclude node_modules"   |

**Conventional Commits format (industry standard):**
```
<type>: <short description>

Types: feat, fix, docs, style, refactor, test, chore, ci
```

**Expected Output:**
```
[main (root-commit) a1b2c3d] Initial commit: Add Node.js app with Dockerfile and project structure
 6 files changed, 150 insertions(+)
 create mode 100644 .gitignore
 create mode 100644 Dockerfile
 create mode 100644 Linux_Commands.md
 create mode 100644 README.md
 create mode 100644 app.js
 create mode 100644 package.json
```

---

### Phase 5: Create a Feature Branch

```bash
# Create a new branch AND switch to it in one command
git checkout -b feature/homepage

# Modern equivalent (Git 2.23+)
git switch -c feature/homepage
```

**Why branches?**
- Branches let you work on a feature without affecting the main codebase.
- If your feature breaks things, `main` is untouched.
- Multiple developers can work on different features simultaneously.

**Expected Output:**
```
Switched to a new branch 'feature/homepage'
```

```bash
# Verify you're on the new branch
git branch
```

**Expected Output:**
```
* feature/homepage    ← the * indicates your current branch
  main
```

---

### Phase 6: Modify README.md on the Feature Branch

```bash
# Make changes to README.md
# (Edit the file using any text editor or IDE)

# After editing, check what changed
git diff README.md
```

**Sample diff output:**
```diff
-# o2h DevOps Assessment
+# o2h DevOps Assessment — Feature: Homepage
+
+## Homepage Feature
+Added a homepage route that returns a greeting message.
```

```bash
# Stage the modified file
git add README.md

# Commit with a meaningful message
git commit -m "Feat: Update README with homepage feature documentation"
```

---

### Phase 7: Merge Feature Branch into Main

```bash
# Switch back to main branch first
git checkout main
# or: git switch main

# Merge the feature branch into main
git merge feature/homepage
```

**Expected Output:**
```
Updating a1b2c3d..e4f5g6h
Fast-forward
 README.md | 5 +++++
 1 file changed, 5 insertions(+)
```

**Types of Merges:**
| Type           | When it happens                          | What it looks like        |
|----------------|------------------------------------------|---------------------------|
| Fast-forward   | No new commits on main since branching   | Linear history            |
| 3-way merge    | Both branches have new commits           | Creates a merge commit    |
| Merge conflict | Same lines changed in both branches      | Manual resolution needed  |

```bash
# After merging, optionally delete the feature branch (clean up)
git branch -d feature/homepage
```

---

### Phase 8: Connect to GitHub and Push

```bash
# Add GitHub remote repository
# Replace YOUR_USERNAME and YOUR_REPO_NAME with your actual values
git remote add origin https://github.com/YOUR_USERNAME/o2h-devops-assessment.git

# Verify remote was added
git remote -v
```

**Expected Output:**
```
origin  https://github.com/YOUR_USERNAME/o2h-devops-assessment.git (fetch)
origin  https://github.com/YOUR_USERNAME/o2h-devops-assessment.git (push)
```

```bash
# Push to GitHub — -u sets 'origin main' as the default for future pushes
git push -u origin main
```

**Expected Output:**
```
Enumerating objects: 8, done.
Counting objects: 100% (8/8), done.
Delta compression using up to 8 threads
Compressing objects: 100% (6/6), done.
Writing objects: 100% (8/8), 3.21 KiB | 3.21 MiB/s, done.
Total 8 (delta 0), reused 0 (delta 0)
To https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
 * [new branch]      main -> main
Branch 'main' set up to track remote branch 'main' from 'origin'.
```

---

## Full Command Sequence (Quick Reference)

```bash
# ── Initial Setup ───────────────────────────────────
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

# ── Initialize ──────────────────────────────────────
cd o2h-devops-assessment
git init

# ── First Commit ────────────────────────────────────
git add .
git commit -m "Initial commit: Add Node.js app with Dockerfile and project structure"

# ── Feature Branch ──────────────────────────────────
git checkout -b feature/homepage
# ... edit README.md ...
git add README.md
git commit -m "Feat: Update README with homepage feature documentation"

# ── Merge Back ──────────────────────────────────────
git checkout main
git merge feature/homepage
git branch -d feature/homepage

# ── Push to GitHub ──────────────────────────────────
git remote add origin https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
git push -u origin main
```

---

## Recommended Branching Strategy: GitHub Flow

For small teams and continuous deployment, **GitHub Flow** is the simplest and most effective strategy:

```
main (always deployable)
  │
  ├── feature/homepage        ← New feature
  ├── feature/api-endpoints   ← Another feature (worked on in parallel)
  ├── fix/login-bug           ← Bug fix
  └── docs/update-readme      ← Documentation update
```

**Rules of GitHub Flow:**
1. `main` is always deployable — never commit broken code directly to it.
2. Create a new branch for every feature or fix.
3. Open a Pull Request to merge your branch back to `main`.
4. Another team member reviews the PR before it's merged.
5. After merging to `main`, deploy immediately.

---

## GitHub Repository URL

```
https://github.com/YOUR_USERNAME/o2h-devops-assessment
```

> Replace `YOUR_USERNAME` with your actual GitHub username after creating the repository.

---

## Recommended GitHub Repository Structure

```
o2h-devops-assessment/
│
├── .github/
│   └── workflows/
│       └── workflow.yml        ← CI/CD pipeline (GitHub Actions)
│
├── screenshots/                ← Evidence screenshots
│
├── README.md                   ← Project documentation
├── app.js                      ← Node.js application
├── package.json                ← Node.js dependencies
├── Dockerfile                  ← Docker configuration
├── .dockerignore               ← Docker build exclusions
├── .gitignore                  ← Git exclusions
├── Linux_Commands.md           ← Task 2 answers
├── Git_Commands.md             ← Task 1 answers (this file)
├── Troubleshooting.md          ← Task 5 answers
└── script.sh                   ← Bonus task bash script
```
