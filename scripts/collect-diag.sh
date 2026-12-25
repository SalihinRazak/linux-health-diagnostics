#!/usr/bin/env bash
# collect-diag.sh - Bundle diagnostic info for L2 escalation
# Usage: ./collect-diag.sh [output_dir]

set -euo pipefail
umask 077

OUT_DIR="${1:-/diag-$(hostname)-$(date +%Y%m%d-%H%M%S)}"
mkdir -p "$OUT_DIR"

FAILED_COMMANDS=()

run_cmd() {
  local desc="$1"
  shift
  if ! "$@" 2>&1; then
    FAILED_COMMANDS+=("$desc")
    return 0
  fi
}

echo "Collecting diagnostics into $OUT_DIR ..."

{
  echo "=== Hostname ==="; hostname
  echo "=== Date ==="; date
  echo "=== Kernel ==="; uname -a
  echo "=== OS Release ==="; cat /etc/os-release
  echo "=== Uptime ==="; uptime
} > "$OUT_DIR/01-system-info.txt"

run_cmd "network interfaces" ip a > "$OUT_DIR/02-network-interfaces.txt"
run_cmd "routing table" ip route > "$OUT_DIR/03-routing-table.txt"
run_cmd "listening ports" ss -tulnp > "$OUT_DIR/04-listening-ports.txt"
run_cmd "disk usage" df -h > "$OUT_DIR/05-disk-usage.txt"
run_cmd "memory usage" free -h > "$OUT_DIR/06-memory.txt"
run_cmd "failed units" systemctl --failed --no-pager > "$OUT_DIR/07-failed-units.txt"
run_cmd "journal errors" journalctl -p err -n 200 --no-pager > "$OUT_DIR/08-journal-errors.txt"
run_cmd "dmesg tail" dmesg | tail -n 100 > "$OUT_DIR/09-dmesg-tail.txt"

if (( ${#FAILED_COMMANDS[@]} > 0 )); then
  {
    echo "=== Commands that failed during collection ==="
    for cmd in "${FAILED_COMMANDS[@]}"; do
      echo "  - $cmd"
    done
  } > "$OUT_DIR/00-collection-errors.txt"
fi

tar -czf "${OUT_DIR}.tar.gz" "$OUT_DIR"
echo "Done: ${OUT_DIR}.tar.gz"

if (( ${#FAILED_COMMANDS[@]} > 0 )); then
  echo ""
  echo "[!] Some commands failed during collection:"
  for cmd in "${FAILED_COMMANDS[@]}"; do
    echo "  - $cmd"
  done
fi
