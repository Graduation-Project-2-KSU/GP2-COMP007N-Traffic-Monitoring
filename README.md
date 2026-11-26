# GP2: Dual-Channel Network Security Monitoring Laboratory

**Course:** NET 496 - Graduation Project 2  
**Academic Year:** 2025–2026  
**Institution:** King Saud University - College of Applied Studies and Community Services  
**Department:** Applied Computing -Computer Networks Track   
**Supervisor:** Dr. Ahmad Ali Awwad Alzubi  
**Google Drive:** [Shared Project Folder(Google Drive)](https://drive.google.com/drive/folders/1itbMt8Iw2z6txtT1Jx2jHxoFjxKt-Zl2?usp=sharing)  

---

## 📌 Project Overview
This project provides an empirical, side-by-side comparative analysis between **manual packet-level inspection (Wireshark)** and an **automated SIEM intrusion detection pipeline (Suricata + ELK Stack)**. Both channels operate concurrently over mirrored live traffic (SPAN session) within a controlled 14-node corporate network emulated on GNS3.

## 🚦 Project Status
- **Pre-attack documentation and single-node SIEM benchmarks are complete** (including the NFR-05 bulk upper-bound benchmark at 5,040.95 EPS; attack-phase NFR-05 pending Phase 3). **Gate G3 remains conditionally passed** pending FR-S01 Nmap scan verification and Abdullah AlWarthan's GNS3 handover.
- **Proposed Deviations D1–D3:** awaiting sign-off from Dr. Ahmad Ali Awwad Alzubi. Signature fields are left blank.
- **Phase 3:** GNS3 attack scenarios are pending handover from Abdullah AlWarthan.

---

## 🗂️ Repository Structure

```text
├── GP2_Final_Report_Draft.md  # IEEE-style draft final report
├── configs/
│   ├── gns3/                 # Cisco IOU startup configurations and topology specs
│   ├── suricata/             # suricata.yaml configuration and Emerging Threats rulesets
│   └── elk/                  # Filebeat (filebeat.yml) and Logstash (logstash.conf) pipelines
├── docs/
│   ├── Architectural_Deviations_Register.md
│   ├── phase1_2_deliverables/   # Phase 1–2 governance, SIEM, performance, and data deliverables
│   └── tasks/                   # Task 01–16 reports
├── scripts/
│   ├── attacks/              # Attack execution scripts (Hydra, Nmap, Metasploit, etc.)
│   └── analysis/             # Scripts for metrics parsing, detection latency, and comparison
├── results/
│   ├── kibana_csv/           # Exported alert records from Kibana Security Solution
│   └── metrics/              # Empirical benchmarking datasets and comparison matrices
├── filters/
│   └── wireshark/            # Standardized display filters mapped per attack scenario
└── README.md                 # Project documentation and setup guide
```