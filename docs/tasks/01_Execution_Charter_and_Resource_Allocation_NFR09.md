# Task 01 — Execution Charter and Resource Allocation (NFR-09)

**Project:** GP2 — Dual-Channel Network Security Monitoring Laboratory, NET 496, Group COMP007N
**Group Leader:** Abdulhamid AlOthman
**Academic Supervisor:** Dr. Ahmad Ali Awwad Alzubi
**Document date:** 27 November 2026

| Item | Value |
|---|---|
| Requirement | NFR-09: 8 vCPU, 16 GB RAM, 200 GB SSD for the experimental host |
| Measured | 5 vCPU; 15 GiB RAM total (4.5 GiB used, 11 GiB available); swap 4.0 GiB, 0 used |
| Disk | 39 GB root filesystem observed in task_hardware_resource_audit_nfr09.png (below the 200 GB full-lab requirement; covered under Proposed Deviation D1) |
| Status | **Not met.** Waiver D1 (`docs/Architectural_Deviations_Register.md`) pending supervisor sign-off |

**Evidence.** `../../results/metrics/hardware_profile.txt` (`lscpu`, `free -h`).

![Hardware resource audit (NFR-09)](../../results/metrics/task_hardware_resource_audit_nfr09.png)

**Charter scope.** Roles: Group Leader (governance, gate sign-off), Security Analyst (GNS3 topology, attacks), Research and SIEM Analyst (Suricata, Logstash, Elasticsearch), Performance Evaluator (hardware, drops, benchmarks), Data Analyst (taxonomy, Wireshark, Kibana).

**Open.** An OOM or `dmesg` extract to support D1.

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
