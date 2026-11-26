# Task 02 — SIEM Pipeline Services

**Requirement:** Operational SIEM chain: Suricata → Filebeat → Logstash → Elasticsearch → Kibana.
**Status:** Configuration verified in repository. Live service state recorded in screenshot only; not re-inspected in this bundle.

| Component | Version or setting | Source |
|---|---|---|
| Suricata | 8.0.8 RELEASE, af-packet on `enp0s1` | `../../results/metrics/suricata_version.txt`; `../../configs/suricata/suricata.yaml` line 661 |
| Filebeat | 8.19.26 (agent metadata in events); input `filestream` | `../../configs/elk/filebeat.yml` |
| Logstash | Beats input on port 5044 | `../../configs/elk/suricata-pipeline.conf` |
| Elasticsearch | `localhost:9200`, index `suricata-%{+YYYY.MM.dd}` | `../../configs/elk/suricata-pipeline.conf` |
| Kibana | Port 5601, Discover on `suricata-*` | `../../results/metrics/kibana_latest_alert.png` |

![SIEM pipeline services](../../results/metrics/task_siem_pipeline_services.png)

**Open.** Confirm the service-status screenshot against the live host before submission.

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
