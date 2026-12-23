# Card Payments Lakehouse (Databricks, Medallion)

Streaming-style pipeline for synthetic card transactions on Databricks,
built with Spark Declarative Pipelines and Unity Catalog.

```mermaid
flowchart LR
  A[Generator: Kafka-style JSON] --> B[Bronze: raw events]
  B --> C[Silver: validated, deduped, hashed IDs]
  B --> Q[Quarantine: failed records]
  C --> D[Gold: merchant daily, channel hourly]
  D --> E[SQL dashboard]
```

## Layers
- **Bronze:** raw events with source file and ingestion time
- **Silver:** parsed, rules enforced (valid amount, currency, IDs),
  duplicates removed, account IDs hashed (SHA-256)
- **Quarantine:** records that failed validation
- **Gold:** approved spend per merchant per day; volume and decline
  rate per channel per hour

## Orchestration
A Databricks job generates new data, then refreshes the pipeline.

## Data
Fully synthetic. No real customer information.

## Limitations
- Free Edition cannot reach an external Kafka broker, so Kafka messages
  are simulated as JSON files in a Unity Catalog Volume
- Runs on a schedule, not continuously
- Next: real Kafka on AWS, CI checks, Databricks Asset Bundles

## Screenshots
(pipeline graph, data quality, job run)
