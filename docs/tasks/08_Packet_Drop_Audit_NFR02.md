# Task 08 — Packet Drop Audit (NFR-02)

**Requirement:** NFR-02: kernel packet drop rate below 1%.
**Result:** 0 kernel drops of 10,999 kernel packets, **0.00%**.
**Status:** **Verified** on the recorded counters.

| Block (UTC) | Uptime | `capture.kernel_packets` | `capture.kernel_drops` |
|---|---|---|---|
| 14:42:27 | 17 m 56 s | 10,500 | 0 |
| 14:42:35 | 18 m 04 s | 10,842 | 0 |
| 14:42:43 | 18 m 12 s | 10,999 | 0 |

**Scope.** The counters are Suricata's cumulative values since its start. The three blocks cover about 16 s of observation in a run that had been up for about 18 minutes.

**Source of the drop counter.** The drop counter comes from `stats_kernel_drops_session2.txt`. The `.pcap` trace files do not store kernel drop counters.

**Why zero lines appear.** `null-values: true` is active at `suricata.yaml` line 479, so zero-valued counters are printed.

**Superseded evidence.** An earlier 266-drop reading (43,221 kernel packets) is superseded and is not cited.

**Evidence.** `../../results/metrics/stats_kernel_drops_session2.txt`, `../../configs/suricata/suricata.yaml`.

![Packet drop audit (NFR-02)](../../results/metrics/task_packet_drop_audit_nfr02.png)

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
