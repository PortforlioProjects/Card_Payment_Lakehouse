-- Step 2: deduplicate on txn_id
CREATE OR REFRESH STREAMING TABLE enterprise.silver.silver_transactions_sql
COMMENT 'Validated, deduplicated transactions';

CREATE FLOW silver_dedup AS AUTO CDC INTO enterprise.silver.silver_transactions_sql
FROM STREAM(enterprise.silver.silver_validated_sql)
KEYS (txn_id)
SEQUENCE BY event_time
STORED AS SCD TYPE 1;
