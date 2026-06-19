#!/bin/bash
# Backup script — copies all .txt files into a backup folder

BACKUP_DIR="backup"

echo "========================================="
echo "   o2h DevOps Assessment — Backup Script "
echo "========================================="
echo "Starting backup process..."
echo ""

# Create the backup directory (-p prevents error if it already exists)
mkdir -p "$BACKUP_DIR"
echo "[1/3] Created backup folder: $BACKUP_DIR"

# Check if any .txt files exist; create sample files if none found
TXT_COUNT=$(ls *.txt 2>/dev/null | wc -l)

if [ "$TXT_COUNT" -eq 0 ]; then
  echo "[INFO] No .txt files found. Creating sample files for demonstration..."
  echo "This is a sample notes file." > notes.txt
  echo "Hello from o2h assessment!"  > hello.txt
  echo "DevOps is awesome."          > devops.txt
  echo ""
fi

# Copy each .txt file into the backup directory
echo "[2/3] Copying .txt files to $BACKUP_DIR/..."
echo ""

for file in *.txt; do
  if [ -f "$file" ]; then
    cp "$file" "$BACKUP_DIR/"
    echo "    Copied: $file → $BACKUP_DIR/$file"
  fi
done

echo ""

# Count backed-up files for the summary
BACKED_UP=$(ls "$BACKUP_DIR"/*.txt 2>/dev/null | wc -l)

echo "[3/3] Backup summary:"
echo "    Source directory : $(pwd)"
echo "    Backup directory : $(pwd)/$BACKUP_DIR"
echo "    Files backed up  : $BACKED_UP .txt file(s)"
echo ""
echo "========================================="
echo "   Backup completed successfully!        "
echo "========================================="
echo ""

# List backup folder contents
echo "Contents of $BACKUP_DIR/:"
ls -lh "$BACKUP_DIR"

exit 0
