# GP2 Repository Taxonomy, Wireshark Forensic Audit, and Kibana Verification Protocol

**Project:** GP2 — Dual-Channel Network Security Monitoring Laboratory
**Course:** NET 496, King Saud University, Group COMP007N
**Author:** Fares AlAnazi (ID 442910338), Data Analyst
**Document date:** 24 November 2026
**Status:** FR-W02 is **Repository-Verified** (5 pure SYN frames on ports 22 and 5601). The Kibana refresh setting is verified, and FR-S06 is **Met — API polling proxy** (§4). The alert export `all_verified_alerts_eve.json` is **Repository-Verified** (149 of 149 alerts exported and counted). FR-S01 (`ET SCAN`) is **open** under gate G3. Group Leader approval recorded; author signature open.

---

## 1. Name Standardization

**Decision (Group Leader, 24 November 2026):** The student's name is standardized to **Fares AlAnazi** across all documents, matching GP1 Table 6.4 and the repository taxonomy. The Work Plan spells it "Fares AlAnazy", and the earlier Drive folder used "Faris Alanazi". Confirm the spelling against the official university roster before submission.

## 2. Repository Architecture and Taxonomy

Repository: `GP2-COMP007N-Traffic-Monitoring`, branch `main`. Top level: `.git`, `.gitignore`, `LICENSE`, `README.md`, `configs/`, `docs/`, `filters/`, `results/`, `scripts/`.

| Path | Contents (as observed) | Status |
|---|---|---|
| `configs/suricata/` | `suricata.yaml` (94,449 bytes) | Populated. `null-values: true` at line 479 |
| `configs/elk/` | `suricata-pipeline.conf`, `filebeat.yml`, `elasticsearch_suricata_mapping.json`, `.gitkeep` | Populated. Pipeline includes `ingest_timestamp`. `filebeat.yml` uses input type `filestream` (`prospector.scanner.check_interval: 1s`) |
| `configs/gns3/` | `.gitkeep` only | **Open (Phase 1)**: 14-node topology pending from Abdullah AlWarthan. Gate G3 is conditional on it |
| `filters/wireshark/` | `.gitkeep` only | Staged for Phase 3 |
| `results/kibana_csv/` | `.gitkeep` only | Staged for Phase 3 |
| `results/metrics/` | `suricata_version.txt`, `et_rules_count.txt`, `hardware_profile.txt`, `full_stats.log`, `stats_kernel_drops.txt` (older run, no drops line), `stats_kernel_drops_session2.txt` (0 drops), `nmap_port22_scan_session.pcap` (26 SYN, 13 ports), `nmap_port22_5601_syn.pcap` (5 pure SYN to .7 on 22 and 5601), `nmap_port22_5601_verified.pcap` (no SYN), `nmap_sanity_probe.pcap` (no SYN), `wireshark_fr_w02_audit.txt` (5), `verified_alert_eve.json` (partial), `nmap_probe_eve.json` (partial), `all_verified_alerts_eve.json` (149 of 149 exported), `nfr01_alert_latency_es.json` (5 probe records of 20 hits), `fr_s06_kibana_refresh_audit.json` (10 refresh intervals), `nfr01_latency_es_record.json`, `kibana_alert_display.png`, `kibana_nmap_alert.png`, `kibana_latest_alert.png`, `elasticsearch_doc_count.json`, `elasticsearch_suricata_mapping.json`, `blacksun_alert_eve.json` (superseded), `baseline_audit_table.csv` | Populated. Duplicate mapping file |
| `results/week10_eps_benchmark` | A single file, not a folder | Superseded by the testbed benchmark. Relocate or rename so its status is visible |
| `scripts/analysis/` | `hardware_monitor.sh`, `baseline_traffic.pcap` | A capture file is stored beside scripts |
| `scripts/attacks/` | `.gitkeep` only | Staged for Phase 3 (Abdullah AlWarthan) |
| `docs/phase1_2_deliverables/` | Four deliverables for Phases 1–2 | Present |

**Phase 3 staging note.** `results/kibana_csv/`, `filters/wireshark/`, and `scripts/attacks/` are intentionally empty until Phase 3 (Weeks 12–13). `configs/gns3/` is a Phase 1 deliverable and is **not** part of that staging.

**Taxonomy corrections.**

1. The earlier 266-drop `stats_kernel_drops.txt` and the earlier 30-packet Nmap pcap were overwritten in the working tree. Restore them from git history, or archive them under new names.
2. `all_verified_alerts_eve.json` holds all 149 alerts reported by Elasticsearch, confirmed by array count. The query is recorded in the file header.
3. Three pcaps are present for the 22/5601 check (`_syn`, `_verified`, and the 13-port sweep). Keep `nmap_port22_5601_syn.pcap` as the canonical FR-W02 capture, and label the others.
4. The message named `kibana_latest_alerts.png`; the file in the repository is `kibana_latest_alert.png`. Rename one of them so the deliverables and the file agree.
5. Move capture files out of `scripts/analysis/` into a dedicated `captures/` folder.
6. **Resolved / Retained** at `results/week10_eps_benchmark` (superseded historical record).
7. Keep one canonical copy of the Elasticsearch mapping (`configs/elk/` or `results/metrics/`).
8. Name one canonical baseline. `baseline_traffic.pcap` (9,525 frames, earlier environment) and `my_baseline_clean.pcap` (65 packets, current validation baseline) must both be labelled.

## 3. Wireshark Forensic Audit

### 3.1 Baseline (earlier capture)

**Scope.** Protocol hierarchy of the earlier baseline capture (`baseline_traffic.pcap`, Linux cooked-mode).

| Protocol | Frames | Share of 9,525 |
|---|---|---|
| Total frames | 9,525 | 100% |
| IPv4 | 7,845 | 82.4% |
| SSDP (within IPv4 UDP) | 6,133 | 64.4% |
| ARP | 961 | 10.1% |
| IPv6 | 718 | 7.5% |

The shares were recomputed from the frame counts and match.

**Withdrawn claims.** The earlier statements of "100% protocol integrity", zero malformed packets, and zero FCS errors are not supported. No malformed-packet or checksum check was run, and cooked-mode captures do not carry the frame check sequence.

### 3.2 SYN probe (FR-W02)

**Filter.** `tcp[13] & 18 == 2 and ip.dst == 192.168.64.7`, equivalent to Wireshark's `tcp.flags.syn==1 && tcp.flags.ack==0 && ip.dst==192.168.64.7`. This matches client-to-server pure SYN frames only.

| Capture | TCP frames | Matching frames | Ports reached |
|---|---|---|---|
| `nmap_port22_5601_syn.pcap` (`14:56:59` UTC) | 10 | **5** (the other 5 are SYN-ACK replies from `192.168.64.7`) | 22 (3 frames), 5601 (2 frames) |
| `nmap_port22_scan_session.pcap` (`14:42:28`–`14:42:30` UTC) | 100 | 26 (SYN bit set, no ACK) | 21, 23, 25, 53, 80, 110, 111, 135, 139, 143, 443, 445, 993 |
| `nmap_port22_5601_verified.pcap` (`14:51:37` UTC) | 50 | 0 | No SYN frames: PSH-ACK and ACK traffic to port 22 |

**Audit file.** `results/metrics/wireshark_fr_w02_audit.txt` reports `FR-W02 Verified Pure SYN Frames (tcp.flags.syn==1 && tcp.flags.ack==0 && ip.dst==192.168.64.7): 5`. This matches the raw count. The file is a text listing, not a Wireshark display-filter result.

**Status.** FR-W02 for ports 22 and 5601 is **Repository-Verified** on the raw count (5).

**Remaining step (recommended).** Open `nmap_port22_5601_syn.pcap` in Wireshark, apply `tcp.flags.syn==1 && tcp.flags.ack==0 && ip.dst==192.168.64.7`, and commit a screenshot showing the displayed count (5) and the Wireshark version.

### 3.3 Still not performed

- A Wireshark audit of `my_baseline_clean.pcap` (65 packets).
- Per-scenario audits for the attacks (FR-W06). Phase 3.

## 4. Kibana Security Solution Dashboard and Auto-Refresh Verification

**Decision (Group Leader, 24 November 2026): primary acceptance threshold is an average auto-refresh interval of 5 seconds or less**, matching the GP1 FR-S06 requirement. The presentation deck's ≤ 30 seconds is retained as the upper ceiling under heavy load. The section numbers the Group Leader cited (GP1 §4.3.2 and Table 4.4) were not re-checked against GP1 in this review.

**Captured.**

- `results/metrics/kibana_latest_alert.png`: Discover on data view `suricata-*`, query `suricata.event_type: "alert"`, last 24 hours, auto-refresh indicator **5 s**. The screenshot records the setting, not the measured intervals. **No scan alert is shown.**
- `results/metrics/fr_s06_kibana_refresh_audit.json`: ten refresh intervals from an automated polling proxy against Kibana `/api/status`. Mean 4.945 s; maximum 5.281 s.
- `results/metrics/kibana_nmap_alert.png` (earlier, six documents) and `results/metrics/kibana_alert_display.png` (earlier, five documents).

**Method disclosure (FR-S06).** The ten intervals are times between an automated script's polling cycles against the Kibana API, paired with the 5 s auto-refresh setting. They are a **proxy** for the Discover auto-refresh cycle, not a timer read from inside the Kibana user interface. The supervisor is to be told that FR-S06 is met on the API proxy. A UI-side measurement, such as a screen recording of the refresh clock, would replace the proxy if the supervisor requires it.

**What the screenshots do not show.** They show the refresh setting and the alerts present. They do not show when a new alert first appeared on screen.

**Pass criteria.**

- Mean refresh interval ≤ 5 s (primary): met on the proxy (4.945 s).
- Maximum refresh interval ≤ 30 s (ceiling under heavy load): met on the proxy (5.281 s).
- For NFR-01 display latency: the first appearance of a new alert on screen is within 5 s of its event time. **Phase 3 pending.**

**Status.** FR-S06 is **Met — API polling proxy**. The display-latency measurement for NFR-01 is **Phase 3 pending**. `results/kibana_csv/` is empty until Phase 3.

## 5. Findings Summary

| # | Finding | Status |
|---|---|---|
| 1 | Name standardized to Fares AlAnazi | Closed (confirm against official roster) |
| 2 | `configs/gns3/` empty | Open (Phase 1; gate G3 conditional on it) |
| 3 | `filters/wireshark/`, `results/kibana_csv/`, `scripts/attacks/` empty | Staged for Phase 3 |
| 4 | 13-port SYN sweep: 26 SYN frames under the filter | Met |
| 5 | Ports 22 and 5601: 5 pure SYN frames under the filter; audit matches | **Repository-Verified** on raw count. Wireshark screenshot recommended |
| 6 | No Suricata scan alert for either sweep; screenshot shows no scan alert | **Open** (FR-S01, G3) |
| 7 | Kibana display with 5 s refresh setting | Setting verified. Alert-to-display latency: Phase 3 pending |
| 8 | Refresh-interval measurement (FR-S06): mean 4.945 s, max 5.281 s | **Met — API polling proxy** (§4) |
| 9 | NFR-02: 0 drops in session-2 counters; configuration verified | **Repository-Verified** (see Ahmed's file §3) |
| 10 | Two baselines; canonical choice not labelled | Open |
| 11 | Capture file stored in `scripts/analysis/` | Open |
| 12 | "100% integrity", zero malformed, zero FCS claims | Withdrawn |
| 13 | `all_verified_alerts_eve.json`: 149 of 149 exported and counted | **Repository-Verified** |

## 6. Sign-off

Author: ____________________ Date ____________ (signature pending)

Group Leader approval: Abdulhamid AlOthman — recorded in the governance file, 24 November 2026.
