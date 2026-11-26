# Task 03 — Suricata YAML Configuration

**Requirement:** Suricata configured on the monitoring interface with EVE JSON output and statistics.
**Status:** Verified in the repository, with stale blocks open.

| Setting | Value | Line |
|---|---|---|
| Capture | af-packet, interface `enp0s1` | 661 |
| Zero-valued counters | `null-values: true` active | 479 |
| Commented duplicate | `#null-values: true` | 373 |
| Stats interval | 8 s | stats block |
| EVE output | `/var/log/suricata/eve.json` | eve-log block (line 98) |
| Rule path | `/var/lib/suricata/rules/suricata.rules` | `default-rule-path` |

**Open items.**
1. Inactive blocks remain for `eth2` (netmap), `enp0s1` (pfring), and `enp4s0f0` (CPU affinity). They do not affect the af-packet run.
2. Two stats blocks with different `null-values` settings (lines 369–373 and 477–479). The active block is the one with `null-values: true`.

**Evidence.** `../../configs/suricata/suricata.yaml`.

![Suricata YAML configuration](../../results/metrics/task_suricata_yaml_config.png)

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
