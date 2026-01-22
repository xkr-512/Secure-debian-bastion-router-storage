#!/usr/bin/env bash
set -euo pipefail

OUT="docs/proofs/21-monitoring-healthcheck.txt"
mkdir -p docs/proofs

run() {
  local host="$1"; shift
  echo "### ${host} :: $*"
  ssh "$host" "$@" 2>&1 | sed 's/\r$//'
  echo
}

{
  echo "cli-client: $(date -Is)"
  echo

  echo "== gw-bastion (router/bastion) =="
  run gw-bastion "hostname; uptime"
  run gw-bastion "ip -br a; ip r"
  run gw-bastion "sudo nft list ruleset | sed -n '1,160p'"
  run gw-bastion "ss -lntp | egrep ':22|:53|:67|:68|:123' || true"

  echo "== srv-storage (storage/shares) =="
  run srv-storage "hostname; uptime"
  run srv-storage "df -hT | sed -n '1,40p'"
  run srv-storage "lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS | sed -n '1,60p'"
  run srv-storage "cat /proc/mdstat || true"
  run srv-storage "sudo ss -lntp | egrep ':22|:2049|:445|:139' || true"

  echo "== cli-client (client) =="
  echo "hostname: $(hostname)"
  echo "uptime: $(uptime)"
  echo
  echo "DNS check:"
  getent hosts deb.debian.org | head -n 2 || true
  echo
  echo "NFS mount:"
  mount | grep /mnt/nfs || true
  echo
  echo "SMB check:"
  if command -v smbclient >/dev/null 2>&1 && [ -f "$HOME/.smbcred" ]; then
    smbclient -L //192.168.56.11 -A "$HOME/.smbcred" | head -n 25
  else
    echo "smbclient or ~/.smbcred missing (ok)"
  fi
  echo
} > "$OUT"

echo "Wrote $OUT"
