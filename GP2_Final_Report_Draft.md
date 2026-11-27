# GP2 Final Report (Draft)

**Title:** A Dual-Channel Network Security Monitoring Laboratory: Empirical Comparison of Manual Packet Inspection (Wireshark) and an Automated SIEM Intrusion Detection Pipeline (Suricata and ELK Stack)

**Course:** NET 496 — Graduation Project 2, King Saud University
**Group:** COMP007N
**Group Leader:** Abdulhamid AlOthman
**Team:** Abdullah AlWarthan (Security Analyst), Mohammed AlOlayan (Research and SIEM Analyst), Ahmed AlAqeel (Performance Evaluator), Fares AlAnazi (Data Analyst)
**Academic Supervisor:** Dr. Ahmad Ali Awwad Alzubi
**Document date:** 24 November 2026
**Document status:** Draft. Phase 1 and Phase 2 single-node results are repository-verified. Phase 3 sections are pending the GNS3 topology and attack captures. Bracketed items marked **[PENDING]** are open and are not results.

---

## Abstract

This report presents a dual-channel network security monitoring laboratory that compares two detection approaches on identical traffic: manual packet-level inspection with Wireshark and automated intrusion detection with Suricata feeding an ELK Stack pipeline. A single-node testbed was built and verified in Phases 1 and 2. Suricata 8.0.8 captures traffic on a single interface through af-packet and loads 53,602 active Emerging Threats rules. Filebeat, Logstash, and Elasticsearch deliver alerts to Kibana. Measured results are as follows. Packet drop rate was 0 of 10,999 kernel packets (0.00%). A pure-SYN probe of ports 22 and 5601 yielded 5 frames under a Wireshark display filter. Suricata-to-Elasticsearch ingestion latency for five live alerts ranged from 1.064 s to 1.598 s. The Kibana auto-refresh mean over ten polling cycles was 4.945 s. The Elasticsearch export contains 149 alerts. A Suricata scan-detection alert for the controlled sweeps is not yet evidenced, and the alert-to-display latency measurement and the complete 14-node topology are scheduled for Phase 3.

**Index Terms:** Network intrusion detection, Suricata, ELK Stack, Elasticsearch, Logstash, Filebeat, Wireshark, SIEM, packet capture, MITRE ATT&CK, Emerging Threats.

---

## I. Introduction

Network security analysts rely on two broad approaches. Packet analysis tools such as Wireshark expose traffic at the frame level and support detailed, manual investigation. Signature-based intrusion detection systems such as Suricata inspect traffic in real time, emit structured alerts, and can feed a Security Information and Event Management (SIEM) platform for search and visualisation. The two approaches differ in latency, coverage, and the effort required to interpret results. This project builds a laboratory in which both approaches observe the same traffic, so that their outputs can be compared on measurable criteria.

The project has three objectives:

1. To build a monitoring laboratory with a Suricata sensor and an ELK SIEM pipeline.
2. To verify, against stated functional and non-functional requirements, the behaviour of each channel.
3. To compare the two channels empirically, using controlled attack scenarios drawn from the MITRE ATT&CK framework.

This draft reports the first two objectives in full for a single-node testbed. The third objective is designed and awaits the Phase 3 scenario captures and the 14-node GNS3 topology.

---

## II. Background

**Wireshark** is a packet analyser. Its display filters select frames by protocol fields. The project uses the filter `tcp.flags.syn==1 && tcp.flags.ack==0`, which matches client-initiated SYN frames without an acknowledgement.

**Suricata** is an open-source network threat detection engine. It reads traffic through af-packet on a named interface and applies rule sets. Its EVE JSON output records alerts, flow metadata, and HTTP transactions. Its statistics log reports capture counters, including the number of kernel packets and kernel drops.

**The ELK Stack** combines Elasticsearch, a search and indexing engine; Logstash, a log-processing pipeline; and Kibana, a visualisation front end. Filebeat is a lightweight shipper that forwards log files to Logstash.

**Emerging Threats** provides the rule set used in this project. The active rule count recorded at deployment was 53,602.

**MITRE ATT&CK** is a catalogue of adversary techniques. The Phase 3 attack set uses the following techniques: port scanning (T1046), SSH brute force (T1110), SQL injection (T1190), and FTP brute force (T1110). It also includes a TCP SYN flood and an EternalBlue exploit (MS17-010).

---

## III. System Architecture and Methodology

### A. Testbed

Phases 1 and 2 use a single Ubuntu monitoring host at 192.168.64.7. The host runs Suricata, Filebeat, Logstash, Elasticsearch, and Kibana. Its hardware profile is 5 vCPU and 15 GiB of RAM (`results/metrics/hardware_profile.txt`). The NFR-09 requirement specifies 8 vCPU and 16 GB RAM, so the difference is recorded as deviation D1 (Section III-E). The 14-node GNS3 topology and the SPAN configuration for IOU1 are Phase 3 deliverables.

### B. Suricata Configuration

Suricata 8.0.8 RELEASE is configured with af-packet on interface `enp0s1` (`configs/suricata/suricata.yaml`, line 661). The stats output is enabled, and `null-values: true` is active at line 479, so zero-valued counters are printed. The EVE JSON log is written to `/var/log/suricata/eve.json`. The rule set resides at `/var/lib/suricata/rules/suricata.rules`.

### C. ELK Pipeline

Filebeat reads `/var/log/suricata/eve.json` with input type `filestream` (identifier `suricata-eve-json`), a `prospector.scanner.check_interval` of 1 s, and backoff settings of 100 ms and 500 ms (`configs/elk/filebeat.yml`). Events are queued in memory with `flush.min_events: 1` and `flush.timeout: 100ms`. They are sent to Logstash on port 5044.

Logstash (`configs/elk/suricata-pipeline.conf`) applies three filters in order. A Ruby filter sets `ingest_timestamp` to the UTC processing time with microsecond precision. A JSON filter parses the message into the `suricata` field. A date filter sets `@timestamp` from `[suricata][timestamp]`, so that `@timestamp` holds the Suricata event time. Output goes to Elasticsearch on `localhost:9200` in daily indices named `suricata-%{+YYYY.MM.dd}`.

Because `@timestamp` is the event time, the ingestion latency is computed as `ingest_timestamp` minus `suricata.timestamp`. This value includes the time Filebeat takes to read and ship the event to Logstash, and it excludes Kibana display time.

### D. Measurement Method

- **Packet drops.** The `capture.kernel_drops` counter from the Suricata stats log, divided by `capture.kernel_packets`.
- **Pure SYN frames.** A Wireshark display filter, expressed in tcpdump form as `tcp[13] & 18 == 2` together with `ip.dst == 192.168.64.7`.
- **Ingestion latency.** The per-alert difference described in Section III-C, taken from Elasticsearch documents.
- **Refresh interval.** Ten consecutive polling cycles against the Kibana `/api/status` endpoint, paired with the 5 s auto-refresh configuration. This is a proxy for the Discover refresh cycle, and it is disclosed as such in Section IV-D.
- **Alert count.** The Elasticsearch query `POST /suricata-*/_search` with `size: 500` and the match `suricata.event_type: alert`.

### E. Deviations

The Group Leader approved the following deviations. Each awaits supervisor sign-off.

| ID | Requirement | Deviation |
|---|---|---|
| D1 | NFR-09 (8 vCPU, 16 GB RAM, 200 GB disk) | Accept 5 vCPU, 15 GiB RAM, and a 39 GB virtual disk (shortfall against the 200 GB requirement) as the authorised virtualised profile. Status: **Proposed (pending supervisor sign-off)** |
| D2 | WBS specifies Suricata 7.x | Accept Suricata 8.0.8 |
| D3 | FR-C01 (30-minute benign baseline) | Accept a 65-packet capture as an accelerated single-node validation baseline |

---

## IV. Phase 1 and 2 Results (Single-Node)

### A. Summary of Requirements

**Table I.** Requirement status for the single-node pipeline.

| Requirement | Threshold | Result | Evidence | Status |
|---|---|---|---|---|
| NFR-01 Ingestion latency | < 5 s | 1.064 s to 1.598 s over 5 alerts | `nfr01_alert_latency_es.json` | Verified (ingestion). Display latency **[PENDING PHASE 3]** |
| NFR-02 Packet drop rate | < 1% | 0 of 10,999 kernel packets (0.00%) | `stats_kernel_drops_session2.txt` | Verified |
| FR-W02 Pure SYN frames to ports 22 and 5601 | Detection by Wireshark filter | 5 frames | `wireshark_fr_w02_audit.txt` | Verified |
| FR-S06 Kibana refresh | Mean ≤ 5 s; maximum ≤ 30 s | Mean 4.945 s; maximum 5.281 s | `fr_s06_kibana_refresh_audit.json` | Met (API polling proxy; supervisor review pending) |
| FR-S01 Suricata scan detection | Alert for the controlled sweep | Not evidenced | Alert export, Kibana capture | Open under gate G3 |
| NFR-09 Compute | 8 vCPU, 16 GB RAM | 5 vCPU, 15 GiB | `hardware_profile.txt` | Not met (D1) |
| NFR-05 Throughput | > 2,000 events per second | 5,040.95 events per second (50,000 events in 9.919 s; 0 errors) | `results/metrics/nfr05_throughput_benchmark.txt` | Measured, bulk upper bound (+152.05% margin). Attack-phase NFR-05 pending Phase 3 |

### B. Packet Drop Rate (NFR-02)

Three statistics blocks were recorded at 14:42:27, 14:42:35, and 14:42:43 UTC, with cumulative kernel packet counts of 10,500, 10,842, and 10,999. The `capture.kernel_drops` counter was 0 in each block. The counters are cumulative from Suricata's start, and the blocks cover a 16-second window of that run. The zero-valued lines appear because `null-values: true` is active. The NFR-02 result is therefore 0 of 10,999 packets, or 0.00%, below the 1% threshold.

### C. Pure SYN Frame Verification (FR-W02)

A capture of 10 TCP frames (`nmap_port22_5601_syn.pcap`) was taken at 14:56:59 UTC during a controlled sweep of ports 22 and 5601. Applying `tcp[13] & 18 == 2` with destination `192.168.64.7` returned five frames: three to port 22 and two to port 5601. The five remaining frames were SYN-ACK replies and were excluded. A separate 13-port sweep (`nmap_port22_scan_session.pcap`) yielded 26 SYN frames. A third capture (`nmap_port22_5601_verified.pcap`) contained no SYN frames.

**[PENDING]** A Wireshark display-filter screenshot of the same capture is recommended to accompany the textual audit.

### D. Ingestion Latency (NFR-01)

Table II lists the five consecutive live alerts. Each alert is an Emerging Threats event, `ET INFO Python SimpleHTTP ServerBanner` (signature identifier 2034636), raised by a `curl` request to a distinct path. The event timestamps and ingestion timestamps are recorded in UTC with microsecond precision.

**Table II.** Suricata-to-Elasticsearch ingestion latency for five live alerts.

| Probe | Suricata timestamp (UTC) | Ingestion timestamp (UTC) | Latency |
|---|---|---|---|
| `/probe_1` | 16:05:34.650612 | 16:05:36.248313 | 1.598 s |
| `/probe_2` | 16:05:34.782879 | 16:05:36.248321 | 1.465 s |
| `/probe_3` | 16:05:34.914927 | 16:05:36.250828 | 1.336 s |
| `/probe_4` | 16:05:35.042038 | 16:05:36.253946 | 1.212 s |
| `/probe_5` | 16:05:35.168403 | 16:05:36.232597 | 1.064 s |

The latencies are below the 5 s threshold, with a maximum of 1.598 s. Two limitations apply. The sample size is five, and the measurement covers ingestion into Elasticsearch, not display in Kibana. Display latency for Severity 1 alerts is **[PENDING PHASE 3 — ABDULLAH ALWARTHAN PCAPS]**.

### E. Alert Export

The Elasticsearch alert export `results/metrics/all_verified_alerts_eve.json` contains `total_elasticsearch_alerts: 149` and `exported_count: 149`. The query used was `POST /suricata-*/_search (size: 500, match suricata.event_type: alert)`. The array length was confirmed as 149.

An earlier Kibana capture displayed 28 documents at its capture time. The count in Elasticsearch has since grown, so the 149 figure is a later, point-in-time export and not a reconciliation with that screenshot.

### F. Kibana Refresh Interval (FR-S06)

Ten polling cycles against the Kibana `/api/status` endpoint produced the following intervals in seconds: 5.281, 4.897, 4.905, 4.891, 4.919, 4.937, 4.908, 4.890, 4.898, and 4.923. The mean is 4.945 s and the maximum is 5.281 s. Both values meet the requirement (mean ≤ 5.0 s; maximum ≤ 30.0 s).

**Disclosure.** These intervals are a proxy. They measure the timing of an automated script polling the Kibana API, paired with the configured 5 s auto-refresh setting. The screenshot `kibana_latest_alert.png` records that setting. It does not record the measured intervals. If the supervisor requires an in-interface measurement, a screen recording of the Kibana refresh clock will be taken. **[PENDING SUPERVISOR REVIEW]**

### G. Scan Detection (FR-S01) and Gate G3

No Suricata alert falls within either SYN-sweep window, and no alert carries a Nmap or ET SCAN signature. The alerts observed during the sessions are the BlackSun user-agent, the Python SimpleHTTP server banner, and an HTTP compression-bomb alert from the Kibana interface. These are HTTP-level events, not scan detections.

Gate G3 (Validation) is labelled as follows, per the Group Leader decision:

> Conditionally Passed for Single-Node SIEM Pipeline — Pending Final GNS3 14-Node Topology Import (`configs/gns3/`) and Scenario 1 Nmap Attack PCAP from Abdullah AlWarthan.

FR-S01 remains open until the Scenario 1 Nmap capture is evaluated against the live ruleset.

---

## V. Phase 3 (Pending)

The chapters in this section are structured for completion. They contain no results, and each item is marked **[PENDING]**.

### A. Fourteen-Node GNS3 Topology and SPAN Configuration

**[PENDING — Abdullah AlWarthan]** The 14-node GNS3 topology will be imported from `configs/gns3/`. The IOU1 switch will mirror traffic to the monitoring host through a SPAN session. The SPAN configuration will be verified before the baseline capture.

**Figure placeholder.** [FIGURE 1 — GNS3 14-node topology diagram, to be inserted]

### B. Attack Scenarios

Six scenarios are planned. Each is mapped to a MITRE ATT&CK technique, and each is executed with a 10-minute flush window before the next, so that alerts and captures from one scenario do not contaminate the next.

**Table III.** Planned attack scenarios and status.

| # | Scenario | MITRE ATT&CK | Owner | Status |
|---|---|---|---|---|
| 1 | Port scan (Nmap) | T1046 | Abdullah AlWarthan | **[PENDING]** |
| 2 | TCP SYN flood | — | Abdullah AlWarthan | **[PENDING]** |
| 3 | SSH brute force | T1110 | Abdullah AlWarthan | **[PENDING]** |
| 4 | SQL injection | T1190 | Abdullah AlWarthan | **[PENDING]** |
| 5 | EternalBlue | MS17-010 | Abdullah AlWarthan | **[PENDING]** |
| 6 | FTP brute force | T1110 | Abdullah AlWarthan | **[PENDING]** |

For each scenario, the following will be recorded: the Wireshark audit of the capture, the Suricata alert count and severities, the Elasticsearch document count, and the Kibana display latency for Severity 1 alerts.

**Table placeholder.** [TABLE 4 — Per-scenario detection results, to be completed]

### C. Elastic ML Anomaly Scoring

**[PENDING — Mohammed AlOlayan]** Elastic machine-learning anomaly scores on a 0 to 100 scale will be produced for the attack sessions and compared with the baseline. The scoring configuration will be documented.

**Figure placeholder.** [FIGURE 2 — Elastic ML anomaly timeline, to be inserted]

### D. Dual-Channel Comparison

**[PENDING]** The comparison will set Wireshark manual inspection against the Suricata-ELK pipeline on the same scenario captures. The criteria are time to first detection, number of detections, false positives, and analyst effort.

### E. Master Empirical Benchmark Matrix

**[PENDING — Ahmed AlAqeel]** The matrix will combine the Phase 1 and 2 results in Section IV with the Phase 3 results. It will include the NFR-05 result verified in Section IV-A (`results/metrics/nfr05_throughput_benchmark.txt`).

**Table placeholder.** [TABLE 5 — Master Empirical Benchmark Matrix, to be completed]

### F. Figures and Tables Index

| Ref | Description | Status |
|---|---|---|
| Table I | Requirement status, single node | Complete |
| Table II | Ingestion latency, five probes | Complete |
| Table III | Planned attack scenarios | Placeholder rows only |
| Figure 1 | GNS3 14-node topology | **[PENDING]** |
| Figure 2 | Elastic ML anomaly timeline | **[PENDING]** |
| Table 4 | Per-scenario detection results | **[PENDING]** |
| Table 5 | Master Empirical Benchmark Matrix | **[PENDING]** |

---

## VI. Discussion and Limitations

The single-node results verify the pipeline's ingestion path, its packet-loss counters, and the controlled SYN-frame count. They do not verify scan detection, display latency, or behaviour at the 14-node scale. Several limitations apply:

1. **Hardware.** The host has 5 vCPU and 15 GiB of RAM, below the NFR-09 profile. Deviation D1 records this. Disk capacity has not been evidenced.
2. **Software version.** Suricata 8.0.8 differs from the 7.x version in the work plan (D2).
3. **Baseline.** The baseline used for false-positive measurement is 65 packets, not the 30-minute capture required by FR-C01 (D3). A zero false-positive count on such a short capture is not a robust rate.
4. **Latency sample.** The ingestion latency rests on five alerts. The measurement excludes Kibana display time.
5. **Refresh measurement.** The FR-S06 intervals come from an API polling proxy and not from the Kibana interface.
6. **Alert completeness.** The export contains 149 alerts. Its relation to the earlier Kibana capture of 28 documents has not been reconciled, because that capture predates the export.
7. **Filebeat input type.** The `filestream` input is the current configuration. An earlier configuration used the deprecated `log` input, and the change is recorded in the repository.

---

## VII. Conclusion

A single-node dual-channel monitoring laboratory was built and verified for ingestion latency, packet-loss counters, and pure SYN-frame counts. Ingestion latency for five live Emerging Threats alerts ranged from 1.064 s to 1.598 s, below the 5 s threshold. The packet-loss counter recorded no drops in 10,999 packets. Two items remain open for the single-node stage: the scan-detection alert for the controlled sweep (FR-S01) and the on-screen display latency. The Phase 3 scenarios, the 14-node topology, the anomaly scoring, and the master benchmark matrix are designed and await the scenario captures.

---

## Acknowledgments

**[PENDING]** Acknowledgments to be added at submission.

---

## References

[1] Wireshark Foundation, "Wireshark User's Guide," Wireshark documentation.

[2] Open Information Security Foundation, "Suricata User Guide," Suricata documentation.

[3] Elastic, "Elasticsearch, Logstash, Kibana, and Filebeat Reference," Elastic documentation.

[4] Proofpoint, "Emerging Threats Open Ruleset," Emerging Threats documentation.

[5] MITRE Corporation, "MITRE ATT&CK Framework," MITRE ATT&CK knowledge base.

[6] Nmap Project, "Nmap Reference Guide," Nmap documentation.

**[PENDING]** Additional references to be added and formatted to IEEE style at submission.

---

## Approval

**Group Leader:** Abdulhamid AlOthman
Signature: ____________________ Date: ____________

**Academic Supervisor:** Dr. Ahmad Ali Awwad Alzubi
Signature: ____________________ Date: ____________ **(open)**
