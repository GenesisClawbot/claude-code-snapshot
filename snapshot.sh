#!/usr/bin/env bash
# snapshot.sh - rsync-based workspace snapshot before Claude Code sessions
# Usage: ./snapshot.sh [workspace_dir]
# Creates a timestamped backup in ~/claude-snapshots/

set -euo pipefail

WORKSPACE="${1:-.}"
WORKSPACE="$(cd "$WORKSPACE" && pwd)"  # resolve to absolute path

SNAPSHOT_DIR="$HOME/claude-snapshots"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
PROJECT_NAME="$(basename "$WORKSPACE")"
DEST="$SNAPSHOT_DIR/${PROJECT_NAME}-${TIMESTAMP}"

# --- Pre-run: check disk space ---
MIN_FREE_MB=500
if command -v df &>/dev/null; then
    FREE_MB="$(df -m "$HOME" | awk 'NR==2 {print $4}')"
    if [ "$FREE_MB" -lt "$MIN_FREE_MB" ]; then
        echo "ERROR: Less than ${MIN_FREE_MB}MB free on disk (${FREE_MB}MB available)."
        echo "Free up space before snapshotting."
        exit 1
    fi
fi

# --- Create snapshot directory ---
mkdir -p "$SNAPSHOT_DIR"

echo "Snapshotting: $WORKSPACE"
echo "Destination:  $DEST"
echo ""

# --- Run rsync ---
rsync \
    --archive \
    --human-readable \
    --exclude='.git/' \
    --exclude='node_modules/' \
    --exclude='__pycache__/' \
    --exclude='*.pyc' \
    --exclude='.DS_Store' \
    "$WORKSPACE/" "$DEST/"

# --- Post-run confirmation ---
SNAPSHOT_SIZE="$(du -sh "$DEST" 2>/dev/null | cut -f1)"
echo ""
echo "Snapshot complete."
echo "  Path: $DEST"
echo "  Size: $SNAPSHOT_SIZE"
echo ""
echo "To restore: rsync --archive \"$DEST/\" \"$WORKSPACE/\""
