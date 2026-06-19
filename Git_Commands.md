# Task 1 — Git & GitHub (20 Marks)

---

## What is Git?

Git is a distributed version control system that tracks changes to files over time, allowing teams to collaborate, review history, revert mistakes, and work on features in isolation.

---

## Step-by-Step Git Commands

### Phase 1: Initial Setup

```bash
git config --global user.name "Your Full Name"
git config --global user.email "your-email@example.com"
git config --list
git config --global init.defaultBranch main
```

Git attaches your name and email to every commit so teams know who made which change.

---

### Phase 2: Initialize the Repository

```bash
cd o2h-devops-assessment
git init
```

Creates a `.git/` directory that tracks all history, branches, and configuration.

**Expected Output:**
```
Initialized empty Git repository in /path/to/o2h-devops-assessment/.git/
```

---

### Phase 3: Check Status and Stage Files

```bash
git status
```

**Sample Output:**
```
On branch main

No commits yet

Untracked files:
    README.md
    app.js
    package.json
    Dockerfile
    Linux_Commands.md
    script.sh
```

```bash
git add .                              # Stage all files
git add README.md                      # Stage a specific file
git add app.js Dockerfile package.json # Stage multiple files
```

**The 3 States of a File in Git:**
```
Working Directory  →  Staging Area  →  Repository
  (you edit here)      (git add)        (git commit)
```

---

### Phase 4: First Commit

```bash
git commit -m "Initial commit: Add Node.js app with Dockerfile and project structure"
```

**Good vs Bad Commit Messages:**

| Bad             | Good                                              |
|-----------------|---------------------------------------------------|
| "fix"           | "Fix: Resolve port conflict in Docker config"     |
| "update stuff"  | "Update: Add health check endpoint to app.js"     |
| "done"          | "Chore: Update .gitignore to exclude node_modules"|

**Conventional Commits format:**
```
<type>: <short description>
Types: feat, fix, docs, style, refactor, test, chore, ci
```

**Expected Output:**
```
[main (root-commit) a1b2c3d] Initial commit: Add Node.js app with Dockerfile and project structure
 6 files changed, 150 insertions(+)
```

---

### Phase 5: Create a Feature Branch

```bash
git checkout -b feature/homepage
# or (Git 2.23+):
git switch -c feature/homepage
```

**Expected Output:**
```
Switched to a new branch 'feature/homepage'
```

```bash
git branch
```

**Output:**
```
* feature/homepage
  main
```

---

### Phase 6: Modify README.md and Commit

```bash
git diff README.md
git add README.md
git commit -m "Feat: Update README with homepage feature documentation"
```

---

### Phase 7: Merge Feature Branch into Main

```bash
git checkout main
git merge feature/homepage
```

**Expected Output:**
```
Updating a1b2c3d..e4f5g6h
Fast-forward
 README.md | 5 +++++
 1 file changed, 5 insertions(+)
```

| Merge Type     | When it happens                        |
|----------------|----------------------------------------|
| Fast-forward   | No new commits on main since branching |
| 3-way merge    | Both branches have new commits         |
| Merge conflict | Same lines changed in both branches    |

```bash
git branch -d feature/homepage   # Clean up after merging
```

---

### Phase 8: Push to GitHub

```bash
git remote add origin https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
git remote -v
git push -u origin main
```

**Expected Output:**
```
To https://github.com/YOUR_USERNAME/o2h-devops-assessment.git
 * [new branch]      main -> main
Branch 'main' set up to track remote branch 'main' from 'origin'.
```

---

## Full Command Sequence (Quick Reference)

```bash
git config --global user.name "Your Name"
git config --global user.email "your@email.com"

cd o2h-devops-assessment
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

---

## Recommended Branching Strategy: GitHub Flow

```
main (always deployable)
  ├── feature/homepage
  ├── feature/api-endpoints
  ├── fix/login-bug
  └── docs/update-readme
```

**Rules:**
1. `main` is always deployable — never commit broken code directly.
2. Create a new branch for every feature or fix.
3. Open a Pull Request to merge back to `main`.
4. Another team member reviews the PR before it's merged.
5. Deploy immediately after merging to `main`.

---

## GitHub Repository URL

```
https://github.com/YOUR_USERNAME/o2h-devops-assessment
```

---

## Repository Structure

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
├── Linux_Commands.md
├── Git_Commands.md
├── Troubleshooting.md
└── script.sh
```
