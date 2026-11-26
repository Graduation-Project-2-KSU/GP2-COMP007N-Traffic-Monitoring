# Task 09 — Baseline False-Positive Rate (NFR-04)

**Requirement:** NFR-04: baseline false positives below 5% of session alerts.
**Reported result:** 0.00% on `my_baseline_clean.pcap`.
**Status:** **Reported; not independently verified.** Open pending the 30-minute baseline replay in Phase 3 (deviation D3).

**What the capture is.** `my_baseline_clean.pcap` is a 65-frame raw packet trace (9,413 bytes): 65 TCP frames, including 10 HTTP frames, and no DNS frames. It is a packet trace, not a Suricata alert log.

**How the 0.00% was produced.** The earlier audit counted High and Medium severity Suricata alerts during the 65-frame baseline. The baseline alert log is not in the repository. The figure therefore rests on a single short sample.

**Limits.**
1. The 65-frame capture is a short sanity sample, not the 30-minute FR-C01 baseline.
2. Only High and Medium alerts were counted.
3. The combined Wireshark file contains no alert data.

**Required.** Re-run on the 30-minute baseline during the GNS3 replay. Count all severities and commit the `eve.json` extract used.

**Evidence.** `../../results/metrics/my_baseline_clean.pcap`, `../../results/metrics/wireshark_combined_baseline_hierarchy.txt`, `../../results/metrics/baseline_audit_table.csv`.

![Baseline false-positive rate (NFR-04)](../../results/metrics/task_baseline_false_positive_nfr04.png)

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
