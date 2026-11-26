# Task 13 — Wireshark Baseline Protocol Hierarchy and I/O Graph

**Requirement:** FR-C01 baseline characterisation; protocol composition of benign traffic.

**Full-volume capture (`baseline_traffic.pcap`, 9,525 frames).**
- Total: 9,525 frames, 3,155,268 bytes.
- IPv4: 7,845 frames (SSDP 6,133; mDNS 281; DHCP 13; NTP 6; IGMP 42; others).
- IPv6: 718 frames (ICMPv6 317; mDNS 290; DHCPv6 28).
- ARP: 961 frames.
- Duration 1,797.685541 s, 60 s I/O intervals; the peak interval is 1,620 to 1,680 s with 469 frames and 166,596 bytes.

**Clean monitoring-node capture (`my_baseline_clean.pcap`, 65 frames).** 65 TCP frames, 9,413 bytes, including 10 HTTP frames. **Zero DNS frames.** Described as HTTP over TCP.

**Evidence.** `../../results/metrics/wireshark_combined_baseline_hierarchy.txt`, `../../scripts/analysis/baseline_traffic.pcap`, `../../results/metrics/my_baseline_clean.pcap`.

![Wireshark protocol hierarchy](../../results/metrics/wireshark_protocol_hierarchy.png)

![Wireshark I/O graph](../../results/metrics/wireshark_baseline_iograph.png)

**Caveat.** The clean capture is 65 frames. It does not stand in for the 30-minute FR-C01 baseline (Task 09, deviation D3).

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
