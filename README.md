# Delta Lake with AWS Glue (Local Development)

Local development environment for [Delta Lake](https://delta.io/) using the official AWS Glue Docker image and MinIO as S3-compatible storage.

## Prerequisites

- Docker and Docker Compose

## Quick Start

```bash
sudo chmod -R 777 notebooks/
docker compose up
```

After startup, access:
- **Jupyter Lab**: http://localhost:8888/lab/
- **MinIO Console**: http://localhost:9000 (user: `minioadmin`, password: `minioadmin`)

## Architecture

| Service | Description | Port |
|---------|-------------|------|
| glue_jupyter | AWS Glue + Spark + Jupyter environment | 8888 |
| minio | S3-compatible object storage | 9000 |
| aws-cli | Initializes bucket and uploads sample data | - |

## Project Structure

```
.
├── data/                    # Sample transaction data (JSON)
├── notebooks/
│   └── 01_deltalake_demo.ipynb   # Delta Lake operations demo
├── Dockerfile               # Custom Glue image with Delta Lake
├── docker-compose.yaml
├── entrypoint.sh
└── hive-site.xml            # Spark/Hive metastore configuration
```

## Demo Notebook

The `01_deltalake_demo.ipynb` notebook demonstrates:

1. **Spark Session Setup** - Configure Spark with MinIO (S3A) connectivity
2. **Table Creation** - Create Delta table with generated partition columns
3. **Data Ingestion** - Read JSON and write to Delta with partitioning
4. **Queries** - SQL and DataFrame API queries
5. **Updates** - In-place record updates (MERGE/UPDATE)
6. **Time Travel** - Query historical versions of data
7. **Table Management** - DESCRIBE, HISTORY, VACUUM operations

### Partitioning Strategy

The table uses a date-based partitioning scheme:

```python
.addColumn("partition_date", "DATE")
.addColumn("partition_year", "INT", generatedAlwaysAs="YEAR(partition_date)")
.addColumn("partition_month", "INT", generatedAlwaysAs="MONTH(partition_date)")
.addColumn("partition_day", "INT", generatedAlwaysAs="DAY(partition_date)")
.partitionedBy("partition_year", "partition_month", "partition_day")
```

The `partition_date` is derived from `created_at` during data ingestion.

## Storage Locations

| Path | Description |
|------|-------------|
| `s3://warehouse/raw/` | Raw JSON source data |
| `s3://warehouse/delta/transactions/` | Delta table storage |

## References

- [AWS Glue Docker Development](https://aws.amazon.com/blogs/big-data/develop-and-test-aws-glue-version-3-0-jobs-locally-using-a-docker-container/)
- [Delta Lake Documentation](https://docs.delta.io/)
- [MinIO Documentation](https://min.io/docs/)
