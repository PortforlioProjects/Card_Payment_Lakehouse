CREATE OR REFRESH MATERIALIZED VIEW enterprise.gold.channel_hourly_sql
COMMENT 'Volume and decline rate per channel per hour'
AS SELECT date_trunc('hour', event_time) AS hour, channel,
          count(*) AS txn_count,
          round(avg(CASE WHEN status = 'DECLINED' THEN 1.0 ELSE 0.0 END), 4) AS decline_rate
FROM enterprise.silver.silver_transactions_sql
GROUP BY date_trunc('hour', event_time), channel;
