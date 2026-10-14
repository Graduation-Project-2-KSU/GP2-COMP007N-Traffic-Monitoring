#!/bin/bash
LOGFILE="baseline_audit_table.csv"
echo "Timestamp,CPU_Usage_%,RAM_Usage_%" > "$LOGFILE"

# Loop 30 times, taking a measurement every 60 seconds (30 minutes total)
for i in {1..30}; do
    TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
    CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
    RAM_USAGE=$(free | awk '/Mem/ {printf "%.2f", $3/$2 * 100}')
    echo "$TIMESTAMP,$CPU_USAGE,$RAM_USAGE" >> "$LOGFILE"
    sleep 60
done
