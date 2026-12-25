#!/usr/bin/env bash
# collect-diag.sh - Bundle diagnostic info for L2 escalation
# Usage: ./collect-diag.sh [output_dir]

set -euo pipefail
umask 077

OUT_DIR="${1:-./diag-$(hostname)-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$OUT_DIR"

echo "Collecting diagnostics into $OUT_DIR ..."

{
  echo "=== Hostname ==="; hostname
  echo "=== Date ==="; date
  echo "=== Kernel ==="; uname -a
  echo "=== OS Release ==="; cat /etc/os-release
  echo "=== Uptime ==="; uptime
} > "$OUT_DIR/01-system-info.txt"

ip a > "$OUT_DIR/02-network-interfaces.txt" 2>&1 || true
ip route > "$OUT_DIR/03-routing-table.txt" 2>&1 || true
ss -tulnp > "$OUT_DIR/04-listening-ports.txt" 2>&1 || true
df -h > "$OUT_DIR/05-disk-usage.txt" 2>&1 || true
free -h > "$OUT_DIR/06-memory.txt" 2>&1 || true
systemctl --failed --no-pager > "$OUT_DIR/07-failed-units.txt" 2>&1 || true
journalctl -p err -n 200 --no-pager > "$OUT_DIR/08-journal-errors.txt" 2>&1 || true
dmesg | tail -n 100 > "$OUT_DIR/09-dmesg-tail.txt" 2>&1 || true

tar -czf "${OUT_DIR}.tar.gz" "$OUT_DIR"
echo "Done: ${OUT_DIR}.tar.gz"
