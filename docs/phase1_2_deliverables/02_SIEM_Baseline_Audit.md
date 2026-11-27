# GP2 SIEM Configuration and Baseline False-Positive Audit

**Project:** GP2 — Dual-Channel Network Security Monitoring Laboratory
**Course:** NET 496, King Saud University, Group COMP007N
**Author:** Mohammed AlOlayan, Research & SIEM Analyst
**Test host:** Ubuntu monitoring server, 192.168.64.7
**Document date:** 24 November 2026
**Status:** Verified and **Repository-Verified**: engine version, rule count, configuration (`null-values: true` at line 479), the Logstash pipeline with the `ingest_timestamp` filter, the Filebeat configuration (`filestream`, `check_interval: 1s`), the mapping, and NFR-01 ingestion latency (1.064–1.598 s over five live alerts). `all_verified_alerts_eve.json` is **Repository-Verified** (149 of 149). Open: no Suricata scan alert exists for the SYN sweeps (FR-S01). The baseline false-positive audit uses a 65-packet capture and is not robust. Group Leader approval recorded; author signature open.

---

## 1. Scope

This audit covers the Suricata configuration, the Logstash pipeline and Filebeat shipper, the Elasticsearch index mapping, the alert records used for the SIEM chapter, and the false-positive audit of the baseline (NFR-04).

## 2. Suricata Configuration

**Verified:**

| Item | Verified value | Source |
|---|---|---|
| Engine version | Suricata 8.0.8 RELEASE | `results/metrics/suricata_version.txt` |
| Active rule count | 53,602 Emerging Threats rules | `results/metrics/et_rules_count.txt` |
| Capture method | `af-packet`, interface `enp0s1` | `configs/suricata/suricata.yaml`, line 661 |
| Stats output | Enabled, interval 8 s; `totals: yes` | `stats` block, lines 368–373 and 473–479 |
| Zero-valued counters | `null-values: true` active at line 479; `#null-values: true` commented at line 373 | `configs/suricata/suricata.yaml` |
| EVE-JSON output | `eve.json` in `/var/log/suricata/` | `eve-log` block, line 98 |
| Rule source | `/var/lib/suricata/rules/suricata.rules` | `default-rule-path`, `rule-files` |

**Correction.** The rule count is 53,602, not 53,603 as previously written.

**Open items.**

1. **Stale template blocks.** `suricata.yaml` still carries inactive blocks for `eth2` (netmap), `enp0s1` (pfring), and `enp4s0f0` (CPU affinity). They do not affect the af-packet run. Remove them or document them as unused.
2. **Duplicate stats block.** Lines 369–373 and 477–479 are two stats-output blocks with different `null-values` settings. Confirm which one Suricata reads. The session-2 archive shows zero counters printed, which implies the active block has `null-values: true`.

## 3. Logstash, Filebeat, and Elasticsearch

| Artifact | Status | Verified content |
|---|---|---|
| `configs/elk/filebeat.yml` | **Repository-Verified** | Input type `filestream` (id `suricata-eve-json`) on `/var/log/suricata/eve.json`; `prospector.scanner.check_interval: 1s`; `backoff: 100ms`; `max_backoff: 500ms`; `queue.mem` with `flush.min_events: 1` and `flush.timeout: 100ms`; output `localhost:5044`. The probe events record `input.type: filestream`, matching the file. The earlier `log` input is no longer in the file |
| `configs/elk/suricata-pipeline.conf` | Verified | `beats` input on 5044; Ruby filter setting `ingest_timestamp` (UTC, microseconds) before the `json` filter; `json` into `[suricata]`; `date` filter on `[suricata][timestamp]`; output `localhost:9200`, index `suricata-%{+YYYY.MM.dd}` |
| Elasticsearch mapping | Verified (schema) | Index `suricata-2026.11.24`; FR-S09 fields under `suricata.*`: `event_type`, `src_ip`, `dest_ip`, `dest_port`, `proto`, `alert.signature`, `alert.severity`, `alert.category`, `timestamp` |

**Timestamp handling.** The `date` filter sets `@timestamp` from `[suricata][timestamp]`, so `@timestamp` is the event time. The `ingest_timestamp` field, set before that filter, records Logstash processing time.

**NFR-01 ingestion latency (Repository-Verified).** `results/metrics/nfr01_alert_latency_es.json` returns five records of 20 hits, the consecutive live alerts for `/probe_1` through `/probe_5`, raised by `ET INFO Python SimpleHTTP ServerBanner` (sid 2034636). The deltas `ingest_timestamp − suricata.timestamp` are:

| Probe | Delta |
|---|---|
| `/probe_1` | 1.598 s |
| `/probe_2` | 1.465 s |
| `/probe_3` | 1.336 s |
| `/probe_4` | 1.212 s |
| `/probe_5` | 1.064 s |

The field measures Suricata-to-Elasticsearch ingestion. It excludes Kibana display time, which is recorded in Phase 3.

**Superseded samples.** The earlier 4.783 s sample (`15:20:15.100000` UTC), with its unexplained provenance, and the 5.313 s and 12.107 s samples from earlier runs are superseded by the five probe records above.

**Document count.** `results/metrics/elasticsearch_doc_count.json` records **2,757** documents in `suricata-2026.11.24` at `2026-11-24T13:53:16Z`. Earlier figures (2,421 and 2,626) carried no timestamp and are superseded.

**Alert records.**

- `results/metrics/all_verified_alerts_eve.json` is **Repository-Verified**: `total_elasticsearch_alerts: 149`, `exported_count: 149`, `len(alerts) = 149`, query `POST /suricata-*/_search (size: 500, match suricata.event_type: alert)`.
- `results/metrics/verified_alert_eve.json` holds two BlackSun alerts (`13:34:09`, `13:39:21`) and is an earlier, partial file.
- `results/metrics/nmap_probe_eve.json` holds the `13:57:16` compression-bomb alert and the `14:45:03` BlackSun alert. It is also partial.

**Kibana display.** `results/metrics/kibana_latest_alert.png` shows Discover on `suricata-*`, query `suricata.event_type: "alert"`, last 24 hours, with the auto-refresh indicator at **5 s**. The capture shows **28** documents at the time of capture. It shows **no scan alert**.

**FR-S06 refresh interval.** `results/metrics/fr_s06_kibana_refresh_audit.json` records ten intervals from an automated `/api/status` polling proxy, mean 4.945 s and maximum 5.281 s. It is a proxy, not a timer read from inside the Kibana interface; see Ahmed's file §6.

**Port-22 and 5601 traffic.**

- `results/metrics/nmap_port22_scan_session.pcap` (100 TCP packets, `14:42:28`–`14:42:30` UTC): 26 SYN-flag frames to `192.168.64.7` on 13 ports (21, 23, 25, 53, 80, 110, 111, 135, 139, 143, 443, 445, 993).
- `results/metrics/nmap_port22_5601_syn.pcap` (10 TCP packets, `14:56:59` UTC): the filter `tcp[13] & 18 == 2` with `ip.dst == 192.168.64.7` gives **5 pure SYN frames**, 3 to port 22 and 2 to port 5601. `wireshark_fr_w02_audit.txt` reports the same count, 5.
- `results/metrics/nmap_port22_5601_verified.pcap` (50 TCP packets, `14:51:37` UTC) has no SYN frames. It is superseded by the `_syn` file for this check.

**No scan alert.** No Suricata alert falls within either SYN-sweep window (`14:42:28`–`14:42:30` UTC, `14:56:59` UTC), so the SIEM chapter must not describe the scan as detected.

**Caution.** The BlackSun and Python-server alerts are HTTP-level events produced by test traffic. They show that the pipeline emits alerts. They do not replace a controlled scan detection.

## 4. Baseline False-Positive Audit (NFR-04)

**Method.** Count Suricata alerts during the benign baseline and divide by total session alerts. NFR-04 requires less than 5%.

**Reported result (`my_baseline_clean.pcap`):**

| Item | Value |
|---|---|
| Packets in capture | 65 |
| High severity alerts | 0 |
| Medium severity alerts | 0 |
| False-positive rate | 0.00% |
| Threshold | < 5% |

**Limits.**

- The capture file and its alert log are not in the repository. The figure is not independently verified.
- The capture has 65 packets. It is not a 30-minute benign capture (FR-C01). Zero alerts in 65 packets does not establish a robust false-positive rate.
- Only High and Medium severity alerts are counted.

**Required follow-up.** Re-run on the 30-minute FR-C01 baseline during full GNS3 replay. Count all severities and commit the `eve.json` extract used.

## 5. Findings Summary

| # | Finding | Status |
|---|---|---|
| 1 | Engine version 8.0.8 | Verified |
| 2 | Rule count 53,602 | Verified (corrected from 53,603) |
| 3 | Active capture on `enp0s1` (af-packet) | Verified |
| 4 | Configs, mapping, FR-S09 fields, `ingest_timestamp` filter; Filebeat `filestream` input with `check_interval: 1s` | **Repository-Verified** |
| 5 | Alert records (BlackSun, compression bomb, Python server banner) | Verified as present in `eve.json` |
| 6 | Document count 2,757 at 13:53:16Z | Verified; earlier counts superseded |
| 7 | Kibana screenshot: 5 s refresh shown; 28 documents; no scan alert | Verified for setting and count; scan alert not evidenced |
| 8 | SYN sweeps: 26 frames on 13 ports; 5 pure SYN frames to ports 22 and 5601; no Suricata scan alert | Pure SYN count **Repository-Verified**; **scan alert open** (FR-S01) |
| 9 | FP audit on 65 packets; not a 30-minute baseline | Open (D3) |
| 10 | Stale template blocks and duplicate stats block in `suricata.yaml` | Open (clean-up) |
| 11 | NFR-01 ingestion latency: 1.064–1.598 s over five probe alerts | **Repository-Verified** (ingestion); display latency Phase 3 |
| 12 | `all_verified_alerts_eve.json`: 149 of 149 exported and counted | **Repository-Verified** |

## 6. Sign-off

Author: ____________________ Date ____________ (signature pending)

Group Leader approval: Abdulhamid AlOthman — recorded in the governance file, 24 November 2026.
