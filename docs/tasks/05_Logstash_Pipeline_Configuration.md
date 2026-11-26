# Task 05 — Logstash and Filebeat Pipeline Configuration

**Requirement:** Event ingestion from Filebeat to Elasticsearch with an event-time `@timestamp` and an ingestion timestamp.
**Status:** **Verified** as committed.

**Logstash filter chain (`../../configs/elk/suricata-pipeline.conf`).**
1. Beats input on port 5044.
2. Ruby filter sets `ingest_timestamp` to the UTC processing time, microsecond precision.
3. JSON filter parses the message into `[suricata]`.
4. Date filter sets `@timestamp` from `[suricata][timestamp]` (event time).
5. Output to `localhost:9200`, index `suricata-%{+YYYY.MM.dd}`.

**Filebeat (`../../configs/elk/filebeat.yml`).** Input `filestream`, id `suricata-eve-json`, path `/var/log/suricata/eve.json`, `prospector.scanner.check_interval: 1s`, backoff 100 ms (max 500 ms), `queue.mem` with `flush.min_events: 1` and `flush.timeout: 100ms`, output `localhost:5044`.

**Note.** An earlier version used the deprecated `log` input. That change is recorded here and is not in the current file.

![Logstash pipeline configuration](../../results/metrics/task_logstash_pipeline_config.png)

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
