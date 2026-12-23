-- Quarantine: records that failed validation
CREATE OR REFRESH STREAMING TABLE enterprise.silver.quarantine_transactions_sql1
COMMENT 'Records that failed validation'
AS SELECT *
FROM (
  SELECT partition, offset, ingested_at,
         from_json(value, 'txn_id STRING, account_id STRING, merchant STRING, mcc STRING, amount DOUBLE, currency STRING, channel STRING, status STRING, event_time STRING') AS t
  FROM STREAM(enterprise.bronze.bronze_transactions_sql1)
)
WHERE NOT coalesce(
  t.txn_id IS NOT NULL AND t.account_id IS NOT NULL AND t.amount > 0
  AND t.currency IN ('AUD','USD','EUR'), false);
