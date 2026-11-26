# Task 04 — Emerging Threats Ruleset Verification

**Requirement:** Active Emerging Threats ruleset loaded by Suricata 8.0.8.
**Result:** 53,602 active rules. The earlier figure of 53,603 was a transcription error and is corrected.
**Status:** **Verified.**

**Evidence.** `../../results/metrics/et_rules_count.txt` ("Active Emerging Threats Rules Count: 53602").

![Emerging Threats ruleset verification](../../results/metrics/task_et_ruleset_verification.png)

**Note.** The Emerging Threats rules include `ET INFO`, `ET USER_AGENTS`, and other categories that generated the observed alerts. No `ET SCAN` alert was observed during the controlled sweeps (see Task 12).

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
