-- Step 1: parse, hash account IDs, validate
CREATE OR REFRESH STREAMING TABLE enterprise.silver.silver_validated_sql (
  CONSTRAINT txn_id_present  EXPECT (txn_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT account_present EXPECT (account_hash IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT amount_positive EXPECT (amount > 0) ON VIOLATION DROP ROW,
  CONSTRAINT currency_valid  EXPECT (currency IN ('AUD','USD','EUR')) ON VIOLATION DROP ROW
)
COMMENT 'Parsed and validated; account IDs hashed'
AS SELECT
  partition, 
  offset, 
  ingested_at,
  t.txn_id,
  sha2(t.account_id, 256) AS account_hash,
  t.merchant, 
  t.mcc, 
  t.amount, 
  t.currency, 
  t.channel, 
  t.status,
  to_timestamp(t.event_time) AS event_time
FROM (
  SELECT partition, offset, ingested_at,
         from_json(value, 'txn_id STRING, account_id STRING, merchant STRING, mcc STRING, amount DOUBLE, currency STRING, channel STRING, status STRING, event_time STRING') AS t
  FROM STREAM(enterprise.bronze.bronze_transactions_sql)
);

-- Step 2: deduplicate on txn_id
CREATE OR REFRESH STREAMING TABLE enterprise.silver.silver_transactions_sql
COMMENT 'Validated, deduplicated transactions';

CREATE FLOW silver_dedup AS AUTO CDC INTO enterprise.silver.silver_transactions_sql
FROM STREAM(enterprise.silver.silver_validated_sql)
KEYS (txn_id)
SEQUENCE BY event_time
STORED AS SCD TYPE 1;

-- Quarantine: records that failed validation
CREATE OR REFRESH STREAMING TABLE enterprise.silver.quarantine_transactions_sql
COMMENT 'Records that failed validation'
AS SELECT *
FROM (
  SELECT partition, offset, ingested_at,
         from_json(value, 'txn_id STRING, account_id STRING, merchant STRING, mcc STRING, amount DOUBLE, currency STRING, channel STRING, status STRING, event_time STRING') AS t
  FROM STREAM(enterprise.bronze.bronze_transactions_sql)
)
WHERE NOT coalesce(
  t.txn_id IS NOT NULL AND t.account_id IS NOT NULL AND t.amount > 0
  AND t.currency IN ('AUD','USD','EUR'), false);
