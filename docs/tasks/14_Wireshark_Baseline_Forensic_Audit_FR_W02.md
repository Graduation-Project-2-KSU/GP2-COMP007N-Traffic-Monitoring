# Task 14 — Combined Dual-Baseline Wireshark Forensic Audit (FR-C01, FR-W02, FR-W06)

**Project:** GP2 — Dual-Channel Network Security Monitoring Laboratory, Group COMP007N
**Author:** Fares AlAnazi, Data Analyst
**Academic Supervisor:** Dr. Ahmad Ali Awwad Alzubi
**Document date:** 27 November 2026

## 1. Full-Volume Protocol Dissector Hierarchy and I/O Graph

Source: `baseline_traffic.pcap`, 9,525 frames (Wireshark Protocol Hierarchy and I/O Graph). Statistics: `../../results/metrics/wireshark_combined_baseline_hierarchy.txt`.

| Measure | Value |
|---|---|
| Total frames | 9,525 (3,155,268 bytes) |
| IPv4 | 7,845 frames; SSDP 6,133; mDNS 281 |
| IPv6 | 718 frames |
| ARP | 961 frames |
| Duration | 1,797.685541 s, 60 s intervals |

![Wireshark protocol hierarchy](../../results/metrics/wireshark_protocol_hierarchy.png)

![Wireshark I/O graph](../../results/metrics/wireshark_baseline_iograph.png)

## 2. Clean Monitoring-Node Baseline

Source: `my_baseline_clean.pcap`, recorded on the monitoring host `192.168.64.7`.

- 65 TCP frames, 9,413 bytes. Ten frames are HTTP over TCP. **No DNS frames.**
- **Packet drops (NFR-02):** 0 kernel drops of 10,999 packets, from `../../results/metrics/stats_kernel_drops_session2.txt` (three intervals, uptime 17m 56s to 18m 12s, observation window of about 16 s). The `.pcap` file does not store drop counters.
- **False positives (NFR-04):** Reported 0.00% from the earlier 65-frame audit. Not independently verified, and a short sample pending the 30-minute replay (deviation D3). The clean capture contains packets, not Suricata alerts.

## 3. Port Scan Display Filter (FR-W02)

Filter: `tcp.flags.syn==1 && tcp.flags.ack==0 && ip.dst==192.168.64.7` (equivalent to `tcp[13] & 18 == 2`).

| Capture | TCP frames | Pure SYN frames |
|---|---|---|
| `nmap_port22_5601_syn.pcap` | 10 | **5** (3 to port 22, 2 to port 5601) |
| `nmap_port22_scan_session.pcap` | 100 | 26 (13 ports) |
| `nmap_port22_5601_verified.pcap` | 50 | 0 |

Audit file: `../../results/metrics/wireshark_fr_w02_audit.txt` (reports 5). **FR-W02 is met on the raw count.**

![Wireshark SYN display filter (FR-W02)](../../results/metrics/task_wireshark_syn_filter_frw02.png)

## 4. Pending Phase 3

**[PENDING — Abdullah AlWarthan's GNS3 `.pcap` files]** FR-W01 and FR-W03 through FR-W08, including the per-scenario FR-W06 audits, await the six attack captures and the 14-node topology.

## 5. Sign-off

Author: ____________________ Date: __________
Academic Supervisor: Dr. Ahmad Ali Awwad Alzubi — ____________________ Date: __________ (pending)
