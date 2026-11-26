# Task 07 — Alert Ingestion Latency (NFR-01)

**Requirement:** NFR-01: alert latency under 5 s.
**Scope of this result:** Suricata-to-Elasticsearch **ingestion latency**, defined as `ingest_timestamp − suricata.timestamp`. Alert-to-display latency on the Kibana dashboard is **Phase 3 pending**.

| Probe | Suricata timestamp (UTC) | Ingestion timestamp (UTC) | Latency |
|---|---|---|---|
| `/probe_1` | 16:05:34.650612 | 16:05:36.248313 | 1.598 s |
| `/probe_2` | 16:05:34.782879 | 16:05:36.248321 | 1.465 s |
| `/probe_3` | 16:05:34.914927 | 16:05:36.250828 | 1.336 s |
| `/probe_4` | 16:05:35.042038 | 16:05:36.253946 | 1.212 s |
| `/probe_5` | 16:05:35.168403 | 16:05:36.232597 | 1.064 s |

**Result.** 1.064 s to 1.598 s over five consecutive live alerts (signature `ET INFO Python SimpleHTTP ServerBanner`, sid 2034636). All are below the 5 s threshold.

**Limits.** Five samples. The measurement excludes Kibana display time.

**Superseded.** The earlier 4.783 s sample (`15:20:15.100000`) and the 5.313 s and 12.107 s samples were taken under earlier configurations and are not used.

**Evidence.** `../../results/metrics/nfr01_alert_latency_es.json`, `../../configs/elk/filebeat.yml`.

![Alert ingestion latency (NFR-01)](../../results/metrics/task_alert_ingestion_latency_nfr01.png)

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
