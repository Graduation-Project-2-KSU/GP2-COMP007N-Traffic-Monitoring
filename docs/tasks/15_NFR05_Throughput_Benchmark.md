# Task 15 — Ingestion Throughput Benchmark (NFR-05)

**Requirement:** NFR-05: indexing throughput above 2,000 events per second.
**Result:** 5,040.95 EPS, measured as a bulk upper bound: 50,000 events in 9.919 s, with 0 bulk errors and 0 write rejections. Margin +152.05% over the threshold.
**Status:** **Measured, bulk upper bound (5,040.95 EPS). Attack-phase NFR-05 pending Phase 3.** Raw output: `../../results/metrics/nfr05_throughput_benchmark.txt`.

**Test configuration.** Elasticsearch 8.19.26 on `192.168.64.7`. Index tuning: 4 shards, 0 replicas, `refresh_interval=30s`, `translog.durability=async`, explicit keyword/ip mappings. Four worker threads, 20 bulk batches in total, 2,500 documents per batch (20 × 2,500 = 50,000 events). The raw file's line reads "4 worker threads x 20 bulk batches (2,500 docs/batch)"; the arithmetic confirms that 20 is the total.

**Arithmetic note.** The raw file records 5,040.95 EPS, computed from the unrounded elapsed time (about 9.9188 s, which prints as 9.919 s). Dividing 50,000 by the printed 9.919 s gives 5,040.8.

**Method limitation.** The requirement defines NFR-05 as the indexing rate read in Kibana Stack Monitoring during peak attack phases, without index lag. This bulk test is an upper-bound capacity test of direct `_bulk` ingestion. It is not the live attack-phase Kibana Stack Monitoring measurement, which is pending Phase 3.

**Index context.** `../../results/metrics/elasticsearch_doc_count.json` records 2,757 documents at `2026-11-24T13:53:16Z`.

**Superseded benchmark.** `../../results/week10_eps_benchmark` is from a different environment (`ens33`, 8 cores, 630,000 injected events). It has six tiers. Tier 4 (target 2,000) records 1,991.6 EPS, which is below the threshold, although the file's status column reads "PASSED". Tiers 5 and 6 record 2,489.3 and 3,145.0 EPS. Because the environment differs from the current host, it is not cited as NFR-05 evidence. Its peak-heap column is not checked against any chart and is not used.

**Supervisor sign-off:** ____________________ Date: __________ (Dr. Ahmad Ali Awwad Alzubi, pending)
