# API → Postgres ETL

A small end-to-end data pipeline that ingests data from a REST API,
stores raw payloads, normalises the data into PostgreSQL, and exposes
reporting-ready SQL views.

Built as a portfolio project to demonstrate practical freelance data engineering work:
syncing from APIs, cleaning and normalising data, producing queryable outputs,
and delivering a reproducible setup.

---

## What the pipeline does

```
DummyJSON API  →  raw storage  →  normalised tables  →  reporting SQL
```

1. Fetches `users`, `posts`, and `comments` from [DummyJSON](https://dummyjson.com) with pagination
2. Stores full JSON payloads in a raw layer for traceability
3. Normalises records into relational tables with foreign keys
4. Exposes SQL views for reporting and downstream use

---

## Tech stack

| Component | Tool |
|---|---|
| Language | Python 3.13 |
| Database | PostgreSQL 15 |
| Infrastructure | Docker / docker-compose |
| HTTP | requests |
| DB driver | psycopg2 |
| Config | python-dotenv |

---

## Repository layout

```
api-postgres-etl/
├── src/
│   ├── config.py          # configuration from environment variables
│   ├── api/
│   │   └── client.py      # DummyJSON API client with pagination
│   ├── db/
│   │   └── connection.py  # database connection helper
│   ├── ingestion/
│   │   └── raw.py         # raw payload storage
│   └── transform/
│       └── normalize.py   # normalization and upsert logic
├── sql/
│   ├── schema/
│   │   ├── 01_raw.sql     # raw layer DDL
│   │   └── 02_normalized.sql  # normalized layer DDL
│   └── reporting/
│       └── 01_views.sql   # reporting views
├── tests/
├── .env.example
├── docker-compose.yml
└── requirements.txt
```

---

## Local setup

**Requirements:** Docker, Python 3.11+

```bash
# 1. Clone and enter the project
git clone <repo-url>
cd api-postgres-etl

# 2. Create local config
cp .env.example .env

# 3. Start PostgreSQL
docker-compose up -d

# 4. Set up Python environment
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

The database schema is applied automatically on first container start.
No manual SQL execution required.

**Verify the setup:**

```bash
python -c "
from dotenv import load_dotenv; load_dotenv()
import src.config as cfg, psycopg2
conn = psycopg2.connect(host=cfg.DB_HOST, port=cfg.DB_PORT,
                        dbname=cfg.DB_NAME, user=cfg.DB_USER, password=cfg.DB_PASSWORD)
cur = conn.cursor()
cur.execute(\"SELECT table_name FROM information_schema.tables WHERE table_schema='public' ORDER BY 1;\")
print([r[0] for r in cur.fetchall()])
conn.close()
"
# Expected: ['comments', 'ingest_runs', 'posts', 'raw_records', 'users']
```

---

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for a detailed description of the pipeline layers,
database schema, and design rationale.

---

## Project status

Under active development. Core pipeline (ingestion → raw storage → normalisation → reporting)
is being implemented incrementally. The database schema and project structure are in place.

---

## Scope

This project demonstrates a narrow, practical ETL scenario:

- REST API ingestion with pagination
- raw data preservation
- relational normalisation
- idempotent reruns
- SQL reporting outputs
- reproducible local setup

It is not intended to demonstrate large-scale distributed systems, streaming,
orchestration frameworks, or cloud infrastructure.
