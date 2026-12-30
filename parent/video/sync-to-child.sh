#!/usr/bin/env bash
# Feather — sync the parent-curated video library to the child laptop.
# Runs on the PARENT PC. Transfers over SSH on the tailnet (MagicDNS name),
# so it works on any WiFi with no public IP. Resumable: interrupted files
# keep their partial data and continue next run.
#
# Usage:
#   ./sync-to-child.sh [--dry-run] [--bwlimit KBPS] [--delete] [SOURCE_DIR]
#   CHILD_HOST=child-laptop CHILD_USER=child ./sync-to-child.sh ~/Videos/Feather
set -eu

SOURCE_DIR="${HOME}/Videos/Feather"
CHILD_HOST="${CHILD_HOST:-child-laptop}"
CHILD_USER="${CHILD_USER:-child}"
DEST_DIR="${DEST_DIR:-Videos}"
DRY_RUN=""
BWLIMIT=""
DELETE=""

usage() {
  printf 'Usage: %s [--dry-run] [--bwlimit KBPS] [--delete] [SOURCE_DIR]\n' "$0"
  printf '  --dry-run       show what would transfer, change nothing\n'
  printf '  --bwlimit KBPS  cap transfer speed (KB/s), e.g. 2000 on slow WiFi\n'
  printf '  --delete        also remove videos on the laptop that are gone here\n'
  printf 'Env: CHILD_HOST (default child-laptop), CHILD_USER (default child),\n'
  printf '     DEST_DIR (default ~/Videos on the laptop)\n'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN="--dry-run" ;;
    --delete) DELETE="--delete" ;;
    --bwlimit)
      shift
      [ $# -gt 0 ] || { printf 'error: --bwlimit needs a value (KB/s)\n' >&2; exit 2; }
      case "$1" in
        ''|*[!0-9]*) printf 'error: --bwlimit must be a number (KB/s)\n' >&2; exit 2 ;;
      esac
      BWLIMIT="--bwlimit=$1"
      ;;
    -h|--help) usage; exit 0 ;;
    -*) printf 'error: unknown option %s\n' "$1" >&2; usage >&2; exit 2 ;;
    *) SOURCE_DIR="$1" ;;
  esac
  shift
done

[ -d "$SOURCE_DIR" ] || {
  printf 'error: source folder not found: %s\n' "$SOURCE_DIR" >&2
  printf 'Create it and put videos there, or pass a folder as an argument.\n' >&2
  exit 1
}
command -v rsync >/dev/null 2>&1 || {
  printf 'error: rsync not installed (Arch/Artix: sudo pacman -S rsync)\n' >&2
  exit 1
}

# Trailing slash: copy the CONTENTS of SOURCE_DIR into ~/Videos on the laptop.
printf 'Syncing %s/ -> %s@%s:~/%s/\n' "$SOURCE_DIR" "$CHILD_USER" "$CHILD_HOST" "$DEST_DIR"
[ -n "$DRY_RUN" ] && printf '(dry run — nothing will be transferred)\n'

# --partial --append-verify: resume interrupted files instead of restarting.
# --info=progress2: one overall progress bar, friendlier than per-file spam.
# shellcheck disable=SC2086  # DRY_RUN/DELETE/BWLIMIT are single flags or empty
rsync --archive --human-readable --info=progress2 \
  --partial --append-verify \
  $DRY_RUN $DELETE $BWLIMIT \
  --exclude='.DS_Store' --exclude='*.part' \
  -e ssh \
  "${SOURCE_DIR}/" "${CHILD_USER}@${CHILD_HOST}:${DEST_DIR}/"

printf 'Done. Videos are in ~/%s on %s.\n' "$DEST_DIR" "$CHILD_HOST"
