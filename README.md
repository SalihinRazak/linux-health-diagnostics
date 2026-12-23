# Linux Health Check & Diagnostic Bundle

L1 on-call scripts for Linux server triage. Built for Cloud Server Operation Engineer workflow (24/7 monitoring, SLA triage, structured L2 escalation).

## Scripts

### scripts/health-check.sh
Quick health snapshot: uptime, CPU, memory, disk, failed systemd units, listening ports, recent journal errors. Returns OK/WARNING based on thresholds.

Usage:
    ./scripts/health-check.sh
    ./scripts/health-check.sh --threshold-disk 80 --threshold-mem 75

### scripts/collect-diag.sh
Bundles system, network, disk, service, and log diagnostics into a timestamped .tar.gz for L2 escalation.

Usage:
    ./scripts/collect-diag.sh

## Sample Output
See sample-output/health-check-sample.txt.

## Commands Practiced (mapped to JD)
- systemctl --failed, journalctl -p err
- ss -tulnp, ip a, ip route
- df -h, free -h, ps, dmesg

## Environment
Tested on Ubuntu 24.04 (WSL2, systemd enabled).
