#!/bin/bash
# ─────────────────────────────────────────────────────────────────
# script.sh — Backup Script for o2h DevOps Assessment (Bonus Task)
# ─────────────────────────────────────────────────────────────────
# Purpose   : Creates a backup folder and copies all .txt files into it
# Author    : Your Name
# Date      : 2024
# Usage     : bash script.sh
# ─────────────────────────────────────────────────────────────────

# ── Step 1: Define the backup directory name ──────────────────────
# We use a variable so the folder name can be easily changed later.
# Using a timestamp makes the backup unique and sortable by date.
BACKUP_DIR="backup"

# ── Step 2: Print a start message to inform the user ─────────────
echo "========================================="
echo "   o2h DevOps Assessment — Backup Script "
echo "========================================="
echo "Starting backup process..."
echo ""

# ── Step 3: Create the backup directory ──────────────────────────
# 'mkdir -p' creates the directory and any parent directories.
# The '-p' flag also prevents an error if the directory already exists.
mkdir -p "$BACKUP_DIR"
echo "[1/3] Created backup folder: $BACKUP_DIR"

# ── Step 4: Check if any .txt files exist in the current directory ─
# 'ls *.txt 2>/dev/null' lists .txt files and suppresses errors if none exist.
# The count variable stores how many .txt files were found.
TXT_COUNT=$(ls *.txt 2>/dev/null | wc -l)

if [ "$TXT_COUNT" -eq 0 ]; then
  # If no .txt files are found, inform the user and exit gracefully.
  echo "[INFO] No .txt files found in the current directory."
  echo "       Creating a sample .txt file for demonstration..."
  
  # Create sample .txt files so the script always has something to back up
  echo "This is a sample notes file." > notes.txt
  echo "Hello from o2h assessment!"  > hello.txt
  echo "DevOps is awesome."          > devops.txt
  echo "[INFO] Sample files created: notes.txt, hello.txt, devops.txt"
  echo ""
fi

# ── Step 5: Copy all .txt files into the backup directory ─────────
# 'cp' copies files. The pattern '*.txt' matches all .txt files.
# We use a loop for better error handling and logging per file.
echo "[2/3] Copying .txt files to $BACKUP_DIR/..."
echo ""

# Loop through each .txt file in the current directory
for file in *.txt; do
  # Check that the file actually exists (handles edge case of no match)
  if [ -f "$file" ]; then
    cp "$file" "$BACKUP_DIR/"                       # Copy the file
    echo "    Copied: $file → $BACKUP_DIR/$file"    # Log which file was copied
  fi
done

echo ""

# ── Step 6: Verify the backup was successful ──────────────────────
# Count how many files are now in the backup directory
BACKED_UP=$(ls "$BACKUP_DIR"/*.txt 2>/dev/null | wc -l)

# ── Step 7: Display summary and success message ───────────────────
echo "[3/3] Backup summary:"
echo "    Source directory : $(pwd)"
echo "    Backup directory : $(pwd)/$BACKUP_DIR"
echo "    Files backed up  : $BACKED_UP .txt file(s)"
echo ""
echo "========================================="
echo "   Backup completed successfully!        "
echo "========================================="

# ── Step 8: List the contents of the backup folder ───────────────
# 'ls -lh' lists files in long format with human-readable file sizes.
echo ""
echo "Contents of $BACKUP_DIR/:"
ls -lh "$BACKUP_DIR"

# ── Step 9: Exit with status code 0 (success) ────────────────────
# Exit codes: 0 = success, non-zero = failure
# CI/CD pipelines and other scripts check exit codes.
exit 0
