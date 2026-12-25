# Linux Health Check & Diagnostic Bundle

![CI](https://github.com/SalihinRazak/linux-health-diagnostics/actions/workflows/ci.yml/badge.svg)

Small bash scripts I put together to make basic Linux server checks faster. Instead of running uptime, free, df, and checking systemd logs one by one, this just dumps everything into one place.

## Scripts

### health-check.sh
Prints a quick snapshot of the machine: uptime, top CPU processes, memory, disk usage, failed systemd services, listening ports, and recent errors from journalctl. Also flags a warning if disk or memory crosses a set threshold.

Example:

```bash
./scripts/health-check.sh
./scripts/health-check.sh --threshold-disk 80 --threshold-mem 75
```

![health-check output](sample-output/health-check-output.png)

![health-check output part 2](sample-output/health-check-output2.png)

### collect-diag.sh
Packages the output of network config, disk, memory, failed units, and recent logs into a .tar.gz file. I use this when I need to attach diagnostics to a ticket or send it over for escalation.

Example:

```bash
./scripts/collect-diag.sh
```

![collect-diag output](sample-output/collect-diag-output.png)

## Notes

Sample output is in `sample-output/health-check-sample.txt`.

Commands used inside the scripts:
- systemctl --failed, journalctl -p err
- ss -tulnp, ip a, ip route
- df -h, free -h, ps, dmesg

Tested on Ubuntu 24.04 running inside WSL2 with systemd enabled.

## Security Notes

- `collect-diag.sh` runs `umask 077` so generated diagnostic archives are only readable by the owner (`600`).
- Diagnostic archives may contain **sensitive information**: internal IP addresses, hostnames, process lists, system logs, and network configuration.
- **Do not upload raw diagnostic archives to GitHub or share them publicly** without reviewing and redacting sensitive data first.

