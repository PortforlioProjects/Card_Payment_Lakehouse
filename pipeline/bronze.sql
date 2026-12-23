CREATE OR REFRESH STREAMING TABLE enterprise.bronze.bronze_transactions_sql
COMMENT 'Raw Kafka-style card transaction events, unmodified'
AS SELECT *,
        _metadata.file_path AS source_file,
        current_timestamp AS ingested_at
FROM STREAM read_files('/Volumes/enterprise/bronze/landing/card_transactions', format => 'json');
