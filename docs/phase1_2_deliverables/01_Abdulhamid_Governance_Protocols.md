# GP2 Governance and Certification Protocols (Phases 1–2)

**Project:** GP2 — Dual-Channel Network Security Monitoring Laboratory (Manual Wireshark Inspection vs. Automated Suricata + ELK SIEM)
**Course:** NET 496, King Saud University, Group COMP007N
**Owner:** Abdulhamid AlOthman, Group Leader
**Test host:** Ubuntu monitoring server, 192.168.64.7
**Document date:** 24 November 2026
**Status:** **Repository-Verified** for NFR-02 (zero kernel drops in the session-2 counters, `null-values: true` active), FR-W02 for ports 22 and 5601 (5 pure SYN frames to `192.168.64.7`, filter `tcp[13] & 18 == 2`), the Filebeat configuration (`filestream`, `check_interval: 1s`, `backoff: 100ms`, `queue.mem` flush settings), and NFR-01 **ingestion latency** (1.064–1.598 s over five live alerts). FR-S06 is **Met — API polling proxy**, method disclosed in `03_Ahmed_Performance_Benchmarks.md` §6. `all_verified_alerts_eve.json` is **Repository-Verified** (149 of 149 alerts exported and counted). Open: alert-to-display latency (Phase 3) and FR-S01 (no Suricata scan alert for any sweep). Gate G3 is labelled per Group Leader decision, with unmet criteria listed in Part E. Deviations in Part F are Group Leader approvals pending supervisor sign-off.

---

## Part A — Week 8: GP2 Execution Charter

**Scope.** Roles, phase gates, evidence rules, and decision authority for GP2.

| Member | Role | Responsibilities |
|---|---|---|
| Abdulhamid AlOthman | Group Leader | Governance, resource audit, gate sign-offs, final report integration |
| Abdullah AlWarthan | Security Analyst | GNS3 topology (`configs/gns3/`), IOU1 SPAN configuration, MITRE ATT&CK attack scripts, attack captures |
| Mohammed AlOlayan | Research & SIEM Analyst | Suricata configuration, Logstash pipeline, Elasticsearch schema, Elastic ML |
| Ahmed AlAqeel | Performance Evaluator | Hardware profiling, packet-drop audit, throughput and latency benchmarks |
| Fares AlAnazi | Data Analyst | Repository taxonomy, Wireshark forensic audits, Kibana exports and dashboard verification |

**Phase gates.** A gate closes when its deliverable and raw evidence exist in the repository and the Group Leader has approved it.

| Gate | Due (Thu) | Deliverable | Exit criterion | Status |
|---|---|---|---|---|
| G0 Charter | 15 Oct 2026 | Parts A and B | Supervisor approval | Group Leader approved; supervisor pending |
| G1 Baseline | 22 Oct 2026 | Part C | 30-minute capture saved; SPAN verified | Open: FR-C01 deviation D3 pending |
| G2 Pipeline | 29 Oct 2026 | Part D | Filebeat → Logstash → Elasticsearch ingest verified | Verified |
| G3 Validation | 5 Nov 2026 | Part E | Probe detected by Suricata and displayed in Kibana; Nmap and Wireshark checks; FR and NFR thresholds met | **Conditionally Passed for Single-Node SIEM Pipeline — Pending Final GNS3 14-Node Topology Import (`configs/gns3/`) and Scenario 1 Nmap Attack PCAP from Abdullah AlWarthan**, per Group Leader decision. Exit criteria unmet (Part E) |

**Evidence rules.** (1) Every reported result traces to a file in the repository. (2) Results are reported as measured. An unmet criterion is recorded as unmet. (3) A gate is not closed on the basis of a summary; the raw artifact must be in the repository.

**Decision authority.** The Group Leader approves gate closure. Changes to NFR thresholds, the attack set, or gate criteria require supervisor approval.

---

## Part B — Week 8: NFR-09 Compute Resource Audit

**Requirement.** NFR-09 specifies 16 GB RAM, 8 vCPU, and 200 GB SSD for the experimental hosts.

**Raw evidence:** `results/metrics/hardware_profile.txt` (`lscpu` and `free -h`).

| Resource | Required | Raw result | Status |
|---|---|---|---|
| vCPU | ≥ 8 | `CPU(s): 5`, one socket, one thread per core | Not met (D1) |
| RAM | ≥ 16 GB | `Mem: 15Gi` total; 4.5Gi used; 6.3Gi free; 5.2Gi buff/cache; 11Gi available | Not met (D1) |
| Swap | — | 4.0Gi, 0 used | Recorded |
| Disk | ≥ 200 GB | 39 GB root filesystem observed in results/metrics/task_hardware_resource_audit_nfr09.png (below 200 GB requirement; Proposed Deviation D1) | Not met (D1) |

**Correction.** The earlier summary gave 3.8 GiB used. The raw output shows 4.5Gi used.

---

## Part C — Week 9: Baseline Certification and NFR-02

**Requirement.** FR-C01 requires a 30-minute benign capture, saved by both tools before the first attack. NFR-02 requires packet loss below 1%. NFR-04 requires baseline alerts below 5% of session alerts.

| Item | Raw evidence | Status |
|---|---|---|
| Baseline capture | `my_baseline_clean.pcap`, 65 packets; not in repository | Not a 30-minute capture |
| Configuration | `configs/suricata/suricata.yaml`: `null-values: true` at line 479 (active stats block). `#null-values: true` remains commented at line 373 in the other block | **Verified** (setting present) |
| NFR-02 run | `results/metrics/stats_kernel_drops_session2.txt`: three blocks, `14:42:27` to `14:42:43` UTC, uptime 17m 56s at the first block. `capture.kernel_packets` 10,500 → 10,999; **`capture.kernel_drops` 0 in each block** | **Repository-Verified:** 0 ÷ 10,999 = 0%, below 1%. The counter is cumulative from Suricata's start (about 14:24:31 UTC) |
| Why the zero line is evidence | The yaml comment for `null-values` reads "print counters that have value 0. Default: no". The zero line therefore appears only if that setting is active in the run | Supports the setting being active at runtime |
| Earlier 266-drop reading | `stats_kernel_drops.txt` previously showed 266 drops at 43,221 kernel packets. That file has since been overwritten and no longer contains the reading | **Missing.** Restore from git history, or keep under a separate name |

**Finding.** NFR-02 is met on the session-2 counters. The scope is Suricata's cumulative counters over a 16-second observation window, which is the record.

**Certification status:** Withheld as the FR-C01 baseline. Accelerated single-node validation baseline is requested under deviation D3.

---

## Part D — Week 10: SIEM Pipeline Operational Readiness

| Artifact | Verified content | Status |
|---|---|---|
| `results/metrics/suricata_version.txt` | "This is Suricata version 8.0.8 RELEASE" | **Verified** |
| `results/metrics/et_rules_count.txt` | "Active Emerging Threats Rules Count: **53602**" | **Verified** |
| `configs/suricata/suricata.yaml` | `af-packet` on `enp0s1` (line 661); `stats` enabled, interval 8 s; `null-values: true` at line 479; `eve-log` enabled; `default-rule-path: /var/lib/suricata/rules` | Verified |
| `configs/elk/suricata-pipeline.conf` | Beats input on 5044; Ruby filter `ingest_timestamp` (UTC, microseconds) before the `json` filter; `json` into `[suricata]`; `date` filter on `[suricata][timestamp]`; output `localhost:9200`, index `suricata-%{+YYYY.MM.dd}` | Verified |
| `configs/elk/filebeat.yml` | Input type `filestream` (id `suricata-eve-json`) on `/var/log/suricata/eve.json`; `prospector.scanner.check_interval: 1s`; `backoff: 100ms`; `max_backoff: 500ms`; `queue.mem` with `flush.min_events: 1` and `flush.timeout: 100ms`; output `localhost:5044`. Records in the probe events show `input.type: filestream` | **Repository-Verified.** The deprecated `log` input used in an earlier version is no longer in the file |
| `configs/elk/elasticsearch_suricata_mapping.json` | Index `suricata-2026.11.24`; FR-S09 fields under `suricata.*` | Verified (schema). Duplicate copy in `results/metrics/` |
| `results/metrics/elasticsearch_doc_count.json` | 2,757 documents in `suricata-2026.11.24` at `2026-11-24T13:53:16Z` | Verified (point in time) |

**Correction.** The rule count is 53,602, not 53,603 as stated earlier. Earlier counts of 2,421 and 2,626 carried no timestamps and are superseded.

---

## Part E — Week 11: Validation Gate (G3)

**Purpose.** A controlled probe must be detected by Suricata, displayed in Kibana, with an Nmap sanity check and a Wireshark check, and all FR and NFR thresholds met, before Phase 3.

| Criterion | Evidence | Status |
|---|---|---|
| 13-port SYN sweep | `results/metrics/nmap_port22_scan_session.pcap` (100 TCP packets, `14:42:28`–`14:42:30` UTC). 26 SYN-flag frames to `192.168.64.7` on ports 21, 23, 25, 53, 80, 110, 111, 135, 139, 143, 443, 445, 993 | **Verified** |
| Ports 22 and 5601 pure SYN frames (FR-W02) | `results/metrics/nmap_port22_5601_syn.pcap` (944 bytes, 10 TCP packets, `14:56:59` UTC). Filter `tcp[13] & 18 == 2` (SYN set, ACK clear) with `ip.dst == 192.168.64.7` gives **5 frames**: 3 to port 22 and 2 to port 5601. `wireshark_fr_w02_audit.txt` reports `5` under the same filter. The five SYN-ACK replies are excluded | **Repository-Verified** on the raw count. A Wireshark display-filter screenshot is recommended |
| Suricata alert for the scan (FR-S01) | No alert falls in either sweep window (`14:42:28`–`14:42:30`, `14:56:59`). No alert carries a Nmap or ET SCAN signature | **Open** |
| Kibana display (`kibana_latest_alert.png`) | Discover shows **28** documents for `suricata.event_type: "alert"` at the time of capture, the newest at `18:20:15` local (`15:20:15` UTC). Auto-refresh indicator reads **5 s**. No scan alert is shown | Setting and count **verified** for that capture. Scan alert not evidenced |
| FR-S06 refresh interval (mean ≤ 5 s, ceiling ≤ 30 s) | `results/metrics/fr_s06_kibana_refresh_audit.json`: ten intervals, mean **4.945 s**, maximum **5.281 s**. Method is an automated `/api/status` polling proxy paired with the 5 s setting | **Met — API polling proxy** (method disclosed) |
| NFR-01 ingestion latency | `results/metrics/nfr01_alert_latency_es.json` (5 probe records of 20 hits): `/probe_1`–`/probe_5` ingestion deltas **1.064 s to 1.598 s** (`ingest_timestamp − suricata.timestamp`) | **Repository-Verified** for ingestion latency |
| NFR-01 alert-to-display latency | No first-appearance time recorded for any alert | **Phase 3 pending.** Severity 1 alerts from the Phase 3 attack scenarios, with a timestamped first-appearance observation |
| Alert log (`all_verified_alerts_eve.json`) | Header: `total_elasticsearch_alerts: 149`, `exported_count: 149`; array length `len(alerts) = 149`; query `POST /suricata-*/_search (size: 500, match suricata.event_type: alert)` recorded in the file | **Repository-Verified** |
| Probe target | Probe traffic and BlackSun traffic involve the host network, not the full GNS3 topology | Not the 14-node topology |

**Group Leader decision (recorded).** G3 is labelled **"Conditionally Passed for Single-Node SIEM Pipeline — Pending Final GNS3 14-Node Topology Import (`configs/gns3/`) and Scenario 1 Nmap Attack PCAP from Abdullah AlWarthan"**.

**Unmet exit criteria the label does not remove.**

1. A Suricata `ET SCAN` or Nmap-signature alert for the sweeps (FR-S01). The Scenario 1 Nmap PCAP from Abdullah AlWarthan will be used to validate live rule evaluation.
2. Alert-to-display latency measured on screen (NFR-01), in Phase 3.

The BlackSun and Python-server alerts are generated by HTTP requests and a local test server. They are not scan detections.

---

## Part F — Deviations (Group Leader Approvals, Pending Supervisor)

Status for each: **Approved by Group Leader (Abdulhamid AlOthman) — Pending Academic Supervisor (Dr. Ahmad Ali Awwad Alzubi) Final Sign-off.**

| ID | Requirement | Deviation | Raw evidence | Remaining condition |
|---|---|---|---|---|
| D1 | NFR-09 (8 vCPU, 16 GB RAM) | Accept 5 vCPU and 15 GiB RAM as the authorized virtualized profile | `hardware_profile.txt` confirms 5 CPUs and 15 GiB total | Commit an OOM or `dmesg` extract, and the disk capacity output |
| D2 | WBS: Suricata 7.x | Accept Suricata 8.0.8 in place of 7.x | `suricata_version.txt` confirms 8.0.8 RELEASE | None for version |
| D3 | FR-C01: 30-minute baseline | Accept the 65-packet capture as an accelerated single-node validation baseline | Capture not in repo | The 30-minute FR-C01 baseline must still be captured during full GNS3 replay |

---

## Part G — Open Items for Phases 1–2

| # | Item | Status |
|---|---|---|
| 1 | Restore the earlier 266-drop `stats_kernel_drops.txt` and the earlier 30-packet pcap, from git history or under new names | Open (evidence overwritten) |
| 2 | Scan alert (`ET SCAN` or Nmap signature) for the `14:42:28`–`14:42:30` and `14:56:59` UTC sweeps | Open (FR-S01, G3) |
| 3 | Full alert export (149 of 149) to `all_verified_alerts_eve.json`, with array count and query | Closed (Repository-Verified) |
| 4 | First-appearance time of a new alert in Kibana, compared with its event time | Open (NFR-01, Phase 3) |
| 5 | Optional: a UI-side screen recording of the Kibana refresh clock, if the supervisor requires more than the API proxy for FR-S06 | Optional (FR-S06) |
| 6 | `configs/gns3/` 14-node topology, six attack pcaps, and Scenario 1 Nmap Attack PCAP (Abdullah AlWarthan) | Open (Phase 1 and Phase 3; G3 conditional on it) |
| 7 | 30-minute FR-C01 baseline capture | Open (D3) |
| 8 | Disk capacity for NFR-09 | 39 GB root filesystem observed in results/metrics/task_hardware_resource_audit_nfr09.png (below 200 GB requirement; Proposed Deviation D1) |
| 9 | OOM or `dmesg` extract for D1 | Open |
| 10 | Duplicate ES mapping in `configs/elk/` and `results/metrics/` | Housekeeping |
| 11 | Superseded files kept for audit trail: `blacksun_alert_eve.json`, `week10_eps_benchmark` | Retained; labelled superseded |

**Phase 3 staging.** `results/kibana_csv/`, `filters/wireshark/`, and `scripts/attacks/` are staged for Phase 3 (Weeks 12–13).

---

## Sign-off

**Group Leader:** Abdulhamid AlOthman, Group COMP007N — approvals and G3 decision recorded 24 November 2026.
Signature: ____________________ (blank; to be signed at submission)

**Academic Supervisor:** Dr. Ahmad Ali Awwad Alzubi
Signature: ____________________ Date: ____________ (open)
