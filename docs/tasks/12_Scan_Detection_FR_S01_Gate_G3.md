# Task 12 — Scan Detection (FR-S01) and Gate G3

**Requirement:** FR-S01: Suricata raises an alert for a controlled Nmap scan within 3 s.
**Result:** No Suricata alert falls within either sweep window (`14:42:28`–`14:42:30` UTC and `14:56:59` UTC). No alert carries a Nmap or ET SCAN signature.
**Status:** **Open** under gate G3.

**Observed alerts.** The alerts observed during the sessions are HTTP-level events: the BlackSun user agent, the Python SimpleHTTP server banner, and an HTTP compression-bomb alert. They are not scan detections.

**Gate G3 label (approved wording).** "Conditionally Passed for Single-Node SIEM Pipeline — Pending Final GNS3 14-Node Topology Import (`configs/gns3/`) and Scenario 1 Nmap Attack PCAP from Abdullah AlWarthan."

**Closure path.** Scenario 1 Nmap capture from Abdullah AlWarthan, evaluated against the live ruleset.

**Evidence.** `../../results/metrics/nmap_port22_scan_session.pcap`, `../../results/metrics/nmap_port22_5601_syn.pcap`, `../../results/metrics/all_verified_alerts_eve.json`.

![Kibana Discover, earlier capture (no Nmap alert)](../../results/metrics/kibana_nmap_alert.png)

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
