-- Step 2: deduplicate on txn_id
CREATE OR REFRESH STREAMING TABLE enterprise.silver.silver_transactions_sql
COMMENT 'Validated, deduplicated transactions';
