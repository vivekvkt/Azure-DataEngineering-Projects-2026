CREATE SCHEMA IF NOT EXISTS SNAPSHOTS;


First Snapshot Run
Inside dbt container:
dbt snapshot

Verify:
SHOW TABLES IN SCHEMA SNAPSHOTS;
