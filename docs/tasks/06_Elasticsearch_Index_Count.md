# Task 06 — Elasticsearch Index Count and Mapping

**Requirement:** Indexed Suricata events in `suricata-2026.11.24` with FR-S09 fields.
**Result:** 2,757 documents at `2026-11-24T13:53:16Z` (point in time).
**Status:** **Verified** as a point-in-time count. The mapping is verified by schema.

**Mapping.** Index `suricata-2026.11.24`; FR-S09 fields under `suricata.*`, including `event_type`, `src_ip`, `dest_ip`, `dest_port`, `proto`, `alert.signature`, `alert.severity`, `alert.category`, and `timestamp`. A duplicate mapping copy exists in `results/metrics/`; one canonical copy is to be kept.

**Note.** The earlier counts of 2,421 and 2,626 carried no timestamps and are superseded.

**Evidence.** `../../results/metrics/elasticsearch_doc_count.json`, `../../configs/elk/elasticsearch_suricata_mapping.json`.

![Elasticsearch index count](../../results/metrics/task_elasticsearch_index_count.png)

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
