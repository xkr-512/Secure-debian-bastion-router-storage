#!/usr/bin/env bash
set -euo pipefail

SRC_HOST="192.168.56.10"
SRC_USER="sysadmin"
SSH_KEY="/home/sysadmin/.ssh/id_ed25519_backup"

DEST_BASE="/srv/storage/backups/gw-bastion"
DATE_DIR="$(date +%F)"
DEST="$DEST_BASE/$DATE_DIR"

mkdir -p "$DEST"

SSH_OPTS=(-i "$SSH_KEY" -o BatchMode=yes -o StrictHostKeyChecking=accept-new)

# ✅ whitelist: configs utiles (évite secrets/root-only)
SOURCES=(
  "/etc/hostname"
  "/etc/hosts"
  "/etc/nftables.conf"
  "/etc/sysctl.d/99-gw-bastion-router.conf"
  "/etc/ssh/sshd_config"
  "/etc/systemd/journald.conf"
  "/etc/lab-backup-test.conf"
)

# Construire les args rsync correctement (un remote par fichier)
REMOTE_SOURCES=()
for p in "${SOURCES[@]}"; do
  REMOTE_SOURCES+=("${SRC_USER}@${SRC_HOST}:${p}")
done

rsync -aHAX --numeric-ids --relative --ignore-missing-args \
  -e "ssh ${SSH_OPTS[*]}" \
  "${REMOTE_SOURCES[@]}" \
  "$DEST/"

{
  echo "date: $(date -Is)"
  echo "source: $SRC_USER@$SRC_HOST (whitelist)"
  echo "dest: $DEST/"
  echo "files:"
  printf "  - %s\n" "${SOURCES[@]}"
  echo "rsync: ok"
} > "$DEST/backup-meta.txt"
