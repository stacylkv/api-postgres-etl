# Architecture

## Pipeline overview

```
DummyJSON API
     │
     ▼ HTTP (paginated)
┌─────────────┐
│  raw layer  │  ingest_runs + raw_records (JSONB payloads)
└─────────────┘
     │
     ▼ parse + upsert
┌──────────────────┐
│ normalized layer │  users, posts, comments (relational tables)
└──────────────────┘
     │
     ▼ SQL views
┌─────────────────┐
│ reporting layer │  v_posts_summary, v_user_activity
└─────────────────┘
```

---

## Layers

### Raw layer

Stores complete API responses as JSONB without modification.
Each record is linked to an `ingest_run` row that tracks when the run happened,
which resource was fetched, and how many records were received.

Purpose: preserve source data, support reprocessing without re-fetching the API.

### Normalized layer

Relational tables derived from the raw layer.
Written with upserts (`ON CONFLICT DO UPDATE`) so repeated pipeline runs
produce consistent results without duplicating rows.

### Reporting layer

SQL views built on top of the normalized tables.
Designed to be queryable directly from a BI tool or handed off to a client
as ready-to-use reporting queries.

---

## Schema

### Raw layer

```sql
ingest_runs (
    id           SERIAL PRIMARY KEY,
    resource     TEXT,           -- 'users' | 'posts' | 'comments'
    started_at   TIMESTAMPTZ,
    finished_at  TIMESTAMPTZ,
    record_count INT,
    status       TEXT            -- 'running' | 'done' | 'error'
)

raw_records (
    id           SERIAL PRIMARY KEY,
    run_id       INT  → ingest_runs(id),
    source_id    INT,            -- original ID from the API
    resource     TEXT,
    payload      JSONB,          -- full API response object
    ingested_at  TIMESTAMPTZ
)
```

### Normalized layer

```sql
users (
    id          INT PRIMARY KEY, -- preserved from source
    username    TEXT,
    email       TEXT,
    first_name  TEXT,
    last_name   TEXT,
    phone       TEXT,
    created_at  TIMESTAMPTZ,
    updated_at  TIMESTAMPTZ
)

posts (
    id          INT PRIMARY KEY,
    user_id     INT → users(id),
    title       TEXT,
    body        TEXT,
    tags        TEXT[],
    reactions   INT,
    created_at  TIMESTAMPTZ,
    updated_at  TIMESTAMPTZ
)

comments (
    id          INT PRIMARY KEY,
    post_id     INT → posts(id),
    user_id     INT → users(id),
    body        TEXT,
    likes       INT,
    created_at  TIMESTAMPTZ,
    updated_at  TIMESTAMPTZ
)
```

### Reporting layer

```sql
v_posts_summary   -- post title, author name, reaction count, comment count
v_user_activity   -- users ranked by post count and comment count
```

---

## Design decisions

**Separate raw and normalized layers.**
Raw payloads are stored untouched before any transformation. This allows reprocessing
from raw without re-calling the API, and makes bugs in transformation logic recoverable.

**Source IDs are preserved.**
The `id` field from the API is used as the primary key in normalized tables.
This keeps the data traceable back to its origin and avoids surrogate key confusion.

**Upserts for idempotency.**
Normalized table writes use `ON CONFLICT (id) DO UPDATE`. Running the pipeline
multiple times produces the same result without duplicating rows.

**SQL is a first-class deliverable.**
Reporting logic lives in SQL views, not Python. This reflects real freelance work
where clients need queryable outputs they can use independently.

**Minimal dependencies.**
The stack is Python + PostgreSQL + Docker. No orchestration framework, no transformation
library, no warehouse layer. This keeps the project portable and easy to hand off.

**Docker for reproducibility.**
The database schema is applied automatically on first container start via
`docker-entrypoint-initdb.d`. A reviewer can run `docker-compose up -d` and have
a working database without any manual setup steps.
