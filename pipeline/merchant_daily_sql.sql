CREATE OR REFRESH MATERIALIZED VIEW enterprise.gold.merchant_daily_sql
COMMENT 'Approved spend per merchant per day'
AS SELECT to_date(event_time) AS txn_date, merchant, currency,
          count(*) AS txn_count, round(sum(amount), 2) AS total_amount
FROM enterprise.silver.silver_transactions_sql
WHERE status = 'APPROVED'
GROUP BY to_date(event_time), merchant, currency;
