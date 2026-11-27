# GP2 Performance Benchmark Reports (NFR-09, NFR-02, NFR-05, NFR-01, FR-S06)

**Project:** GP2 — Dual-Channel Network Security Monitoring Laboratory
**Course:** NET 496, King Saud University, Group COMP007N
**Author:** Ahmed AlAqeel (443910199), Performance Evaluator
**Test host:** Ubuntu monitoring server, 192.168.64.7
**Document date:** 24 November 2026
**Status:** NFR-02 and NFR-01 (ingestion latency) are **Repository-Verified**. FR-S06 is **Met — API polling proxy, method disclosed**. NFR-09 is **not met** under waiver D1 (5 vCPU, 15 GiB). Disk capacity: 39 GB root filesystem observed in the audit screenshot (Proposed Deviation D1). NFR-05 is a **measured bulk upper bound** (5,040.95 EPS; raw output `results/metrics/nfr05_throughput_benchmark.txt`); attack-phase NFR-05 is pending Phase 3. Alert-to-display latency on the Kibana dashboard is **Phase 3 pending**. Group Leader approval recorded; author signature open.

---

## 1. Summary

| Requirement | Threshold | Result | Raw evidence | Status |
|---|---|---|---|---|
| NFR-09 Compute | ≥ 8 vCPU, ≥ 16 GB RAM | 5 vCPU; 15 GiB total | `hardware_profile.txt` | Not met; 39 GB root filesystem observed (below 200 GB requirement; Proposed Deviation D1) |
| NFR-02 Packet loss | < 1% | 0 kernel drops ÷ 10,999 kernel packets = 0% | `stats_kernel_drops_session2.txt`; `suricata.yaml` line 479 | **Repository-Verified** (scope in §3) |
| NFR-05 Throughput | > 2,000 EPS | 5,040.95 EPS (50,000 events in 9.919 s; 0 write rejections; +152.05% margin) | `nfr05_throughput_benchmark.txt` | **Measured, bulk upper bound.** Attack-phase NFR-05 pending Phase 3 |
| NFR-01 Alert latency | < 5 s | Ingestion latency 1.064 s – 1.598 s over 5 live alerts (`ingest_timestamp − suricata.timestamp`) | `nfr01_alert_latency_es.json`; `configs/elk/filebeat.yml` | **Repository-Verified for ingestion latency.** Alert-to-display latency: Phase 3 pending |
| FR-S06 Kibana refresh | Mean ≤ 5 s; max ≤ 30 s | Mean 4.945 s; max 5.281 s, over 10 cycles | `fr_s06_kibana_refresh_audit.json`; `kibana_latest_alert.png` (setting) | **Met — API polling proxy** (§6) |

## 2. NFR-09 Hardware Profile

**Raw file:** `results/metrics/hardware_profile.txt` (`lscpu` and `free -h`).

| Resource | Raw result | Required | Result |
|---|---|---|---|
| vCPU | `CPU(s): 5` (one socket, one thread per core) | 8 | Not met (waiver D1) |
| RAM total | 15Gi | 16 GB | Not met (waiver D1) |
| RAM used | 4.5Gi (6.3Gi free, 5.2Gi buff/cache, 11Gi available) | — | Recorded |
| Swap | 4.0Gi, 0 used | — | Recorded |
| Disk | 39 GB root filesystem (from the audit screenshot `task_hardware_resource_audit_nfr09.png`; not in `hardware_profile.txt`) | 200 GB | Observed; below requirement (D1) |

**Correction.** The earlier summary gave 3.8 GiB used. The raw output shows 4.5Gi used.

**Method note.** `scripts/analysis/hardware_monitor.sh` records RAM as a percentage. The five 100% CPU samples in the earlier 30-minute log (23:56:43, 23:57:44, 00:00:44, 00:12:48, 00:18:49) are not explained by the script. Check them against `top` before citing them as saturation.

## 3. NFR-02 Packet Drop Audit

**Raw file:** `results/metrics/stats_kernel_drops_session2.txt`, with `configs/suricata/suricata.yaml`.

| Block (UTC) | `capture.kernel_packets` | `capture.kernel_drops` |
|---|---|---|
| 14:42:27 (uptime 17m 56s) | 10,500 | 0 |
| 14:42:35 (uptime 18m 04s) | 10,842 | 0 |
| 14:42:43 (uptime 18m 12s) | 10,999 | 0 |

**Result.** 0 ÷ 10,999 = 0%, below the 1% threshold.

**Scope.** Suricata's counters are cumulative from its start, about 14:24:31 UTC. The three blocks cover 16 s of that run. The reading is for the whole run to 14:42:43 UTC.

**Why the zero lines count.** `suricata.yaml` line 479 sets `null-values: true`, whose comment reads "print counters that have value 0. Default: no". A zero `capture.kernel_drops` line appears only while that setting is active. Line 373 keeps `#null-values: true` commented in the other stats block.

**Earlier evidence.** The 266-drop reading (43,221 kernel packets) cited in earlier versions is no longer in `stats_kernel_drops.txt`. It must be restored from git history before it is cited.

**Scope note.** The 65-packet baseline decoder result (0 invalid, 0.00%) is not the NFR-02 method.

## 4. NFR-05 Ingestion Throughput

**Method.** Four worker threads, 20 bulk batches in total (20 × 2,500 = 50,000 events; 2,500 documents per batch), against Elasticsearch 8.19.26 on the monitoring host. Index tuning: 4 shards, 0 replicas, `refresh_interval=30s`, `translog.durability=async`.

| Metric | Reported value |
|---|---|
| Events indexed | 50,000 |
| Elapsed time | 9.919 s |
| Bulk errors / write rejections | 0 / 0 |
| Throughput | 5,040.95 EPS |
| Margin over 2,000 EPS | +152.05% |
| Earlier figure | A previously reported figure with no raw output is withdrawn |

**Status.** **Measured, bulk upper bound (5,040.95 EPS). Attack-phase NFR-05 pending Phase 3.** The raw output is `results/metrics/nfr05_throughput_benchmark.txt` (timestamp 2026-11-26T23:26:00 UTC; PASSED against the 2,000 EPS threshold). The file's 5,040.95 EPS is computed from the unrounded elapsed time, about 9.9188 s, which prints as 9.919 s. Dividing 50,000 by the printed 9.919 s gives 5,040.8.

**Index count.** `elasticsearch_doc_count.json` records 2,757 in `suricata-2026.11.24` at `2026-11-24T13:53:16Z`.

**Method limitation.** NFR-05 is defined as the indexing rate read in Kibana Stack Monitoring during peak attack phases, without index lag. A bulk test shows an upper bound, not sustained throughput under attack.

**Legacy benchmark.** `results/week10_eps_benchmark` is a six-tier run from a different environment (`ens33`, 8 cores, 630,000 injected events). It is superseded and kept for the audit trail. Its Tier 4 row (target 2,000) records 1,991.6 EPS, below the threshold, although the file labels it PASSED. Tiers 5 and 6 record 2,489.3 and 3,145.0 EPS. Because the environment differs, it is not cited as NFR-05 evidence. Its peak-heap column is not checked against any chart and is not used.

## 5. NFR-01 Alert Latency

**Raw files:** `results/metrics/nfr01_alert_latency_es.json`, `configs/elk/filebeat.yml`.

**Measurement.** The export is a `POST /suricata-*/_search` sorted by `ingest_timestamp` descending, returning 5 of 20 hits. The five records are the consecutive live alerts for `/probe_1` through `/probe_5`, each raised by `ET INFO Python SimpleHTTP ServerBanner` (sid 2034636) on the `enp0s1` interface, with unmodified Suricata timestamps. The inputs are `filestream`, matching the current `filebeat.yml`.

| Probe | `suricata.timestamp` (UTC) | `ingest_timestamp` (UTC) | Delta |
|---|---|---|---|
| `/probe_1` | 16:05:34.650612 | 16:05:36.248313 | 1.598 s |
| `/probe_2` | 16:05:34.782879 | 16:05:36.248321 | 1.465 s |
| `/probe_3` | 16:05:34.914927 | 16:05:36.250828 | 1.336 s |
| `/probe_4` | 16:05:35.042038 | 16:05:36.253946 | 1.212 s |
| `/probe_5` | 16:05:35.168403 | 16:05:36.232597 | 1.064 s |

**What this measures.** The table measures **Suricata-to-Elasticsearch ingestion latency** (`ingest_timestamp − suricata.timestamp`). It does not measure the time at which an alert appears on the Kibana dashboard. The `ingest_timestamp` field is written by the Logstash ruby filter when the event passes the pipeline, so it precedes display.

**Superseded samples.** The earlier 4.783 s sample (`15:20:15.100000`) and the 5.313 s and 12.107 s samples from the `14:45:03` and `14:51:38` alerts are superseded. The earlier samples were taken under a different Filebeat configuration, and the 4.783 s sample had a provenance question that is not part of the current export.

**Phase 3 pending.** Alert-to-display latency for Severity 1 alerts from the Phase 3 attack scenarios is to be recorded with a timestamped first-appearance observation on the Kibana dashboard, once Abdullah AlWarthan delivers the GNS3 attack PCAPs.

## 6. FR-S06 Kibana Refresh Interval

**Raw file:** `results/metrics/fr_s06_kibana_refresh_audit.json`. **Visual record:** `results/metrics/kibana_latest_alert.png`, which shows the Discover auto-refresh setting of 5 s.

**Measurement.** Ten consecutive polling cycles against Kibana `/api/status`, each cycle paired with the 5 s auto-refresh setting. Intervals in seconds: 5.281, 4.897, 4.905, 4.891, 4.919, 4.937, 4.908, 4.890, 4.898, 4.923. Mean 4.945 s; maximum 5.281 s.

**Acceptance.** Mean ≤ 5.0 s: **met** (4.945 s). Maximum ≤ 30.0 s: **met** (5.281 s).

**Methodology disclosure.** The intervals are times between an automated script's polling cycles against the Kibana API. They are a **proxy** for the Discover auto-refresh cycle, not a timer read from inside the Kibana user interface. The screenshot records the configured setting, not the measured intervals. The supervisor should be told that FR-S06 is met on the API proxy. A UI-side measurement, for example a screen recording of the refresh clock, would replace the proxy if the supervisor requires it.

## 7. Sign-off

Author: ____________________ Date ____________ (signature pending)

Group Leader approval: Abdulhamid AlOthman — recorded in the governance file, 24 November 2026.
