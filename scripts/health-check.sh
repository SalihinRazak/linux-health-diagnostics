#!/usr/bin/env bash
# health-check.sh - Quick L1 health snapshot for a Linux server
# Usage: ./health-check.sh [--threshold-disk 90] [--threshold-mem 85]

set -euo pipefail

DISK_THRESHOLD=90
MEM_THRESHOLD=85

while [[ $# -gt 0 ]]; do
  case "$1" in
    --threshold-disk) DISK_THRESHOLD="$2"; shift 2 ;;
    --threshold-mem)  MEM_THRESHOLD="$2";  shift 2 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

HOSTNAME=$(hostname)
NOW=$(date '+%Y-%m-%d %H:%M:%S %Z')
WARNINGS=()

echo "=========================================="
echo " Linux Health Check - $HOSTNAME"
echo " Time: $NOW"
echo "=========================================="

echo ""
echo "[1] Uptime & Load"
uptime

echo ""
echo "[2] CPU Usage (top 5 processes)"
ps -eo pid,comm,%cpu --sort=-%cpu | head -n 6

echo ""
echo "[3] Memory"
free -h
MEM_USED_PCT=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
echo "Memory used: ${MEM_USED_PCT}%"
if (( MEM_USED_PCT >= MEM_THRESHOLD )); then
  WARNINGS+=("Memory usage ${MEM_USED_PCT}% >= ${MEM_THRESHOLD}%")
fi

echo ""
echo "[4] Disk Usage"
df -h --output=source,size,used,avail,pcent,target | grep -v tmpfs
while read -r pct mount; do
  pct_num=${pct%\%}
  if (( pct_num >= DISK_THRESHOLD )); then
    WARNINGS+=("Disk ${mount} at ${pct} (threshold ${DISK_THRESHOLD}%)")
  fi
done < <(df -h --output=pcent,target | tail -n +2 | grep -v tmpfs)

echo ""
echo "[5] Failed systemd Units"
systemctl --failed --no-pager || true

echo ""
echo "[6] Listening Ports"
ss -tulnp 2>/dev/null | head -n 20 || echo "ss not available"

echo ""
echo "[7] Recent Errors (last 20 lines from journal)"
journalctl -p err -n 20 --no-pager 2>/dev/null || echo "journalctl not available"

echo ""
echo "=========================================="
if (( ${#WARNINGS[@]} == 0 )); then
  echo " STATUS: OK - No threshold warnings"
else
  echo " STATUS: WARNING"
  for w in "${WARNINGS[@]}"; do
    echo "  - $w"
  done
fi
echo "=========================================="
