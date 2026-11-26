# Architectural Deviations Register — GP2 (Phases 1–2)

**Project:** GP2 — Dual-Channel Network Security Monitoring Laboratory, Group COMP007N
**Academic Supervisor:** Dr. Ahmad Ali Awwad Alzubi
**Group Leader:** Abdulhamid AlOthman
**Document date:** 27 November 2026

Each deviation below is approved by the Group Leader and awaits supervisor sign-off. Signatures are left blank.

## Proposed Deviations (Pending Supervisor Sign-off)

| ID | Requirement | Deviation | Evidence | Condition to close |
|---|---|---|---|---|
| D1 | NFR-09: 8 vCPU, 16 GB RAM, 200 GB SSD | Accept 5 vCPU and 15 GiB RAM as the authorised virtualised profile. 39 GB root filesystem observed in task_hardware_resource_audit_nfr09.png (below the 200 GB full-lab requirement; covered under Proposed Deviation D1) | `hardware_profile.txt`; `task_hardware_resource_audit_nfr09.png` | OOM or `dmesg` extract |
| D2 | WBS: Suricata 7.x | Accept Suricata 8.0.8 RELEASE | `suricata_version.txt` | None for version |
| D3 | FR-C01: 30-minute benign baseline | Accept the 65-frame `my_baseline_clean.pcap` as an accelerated single-node sanity baseline | `my_baseline_clean.pcap`; combined Wireshark statistics | 30-minute baseline captured during GNS3 replay |

## Methodology Caveats (disclosed, not deviations)

| ID | Requirement | Caveat | Evidence |
|---|---|---|---|
| M1 | FR-S06 | Refresh intervals are measured with an API polling proxy against `/api/status`, paired with the 5 s setting. Not measured inside the Kibana interface | `fr_s06_kibana_refresh_audit.json` |
| M2 | NFR-01 | Latency measured is Suricata-to-Elasticsearch ingestion. Kibana display latency is Phase 3 | `nfr01_alert_latency_es.json` |
| M3 | NFR-02 | Drop counters are cumulative Suricata counters from a run of about 18 minutes. Observation window of about 16 s. `.pcap` files do not hold drop counts | `stats_kernel_drops_session2.txt` |
| M4 | NFR-04 | 0.00% false-positive rate is reported from a 65-frame capture, not independently verified | Task 09 |
| M5 | NFR-05 | NFR-05 Bulk Upper Bound: The 5,040.95 EPS benchmark (nfr05_throughput_benchmark.txt) measures direct Elasticsearch _bulk ingestion with tuned index settings (refresh_interval=30s, async translog) as an upper-bound capacity test, not the live attack-phase Kibana Stack Monitoring measurement defined in NFR-05 (pending Phase 3). | `results/metrics/nfr05_throughput_benchmark.txt` |

## Open Items (Not Deviations)

| Item | Status |
|---|---|
| FR-S01 Scan detection (Nmap, ET SCAN) | Open under gate G3. Awaits Scenario 1 Nmap PCAP from Abdullah AlWarthan |
| FR-W01, FR-W03 to FR-W08 | Phase 3. Awaits six attack PCAPs |
| 14-node GNS3 topology (`configs/gns3/`) | Phase 3 deliverable from Abdullah AlWarthan |
| Superseded evidence (266-drop stats reading; 30-packet Nmap pcap) | Not cited; the verified artifacts in `results/metrics/` are used |

## Supervisor Sign-off

Academic Supervisor: Dr. Ahmad Ali Awwad Alzubi
Signature: ____________________ Date: ____________ (pending)
