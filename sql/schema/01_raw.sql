-- Raw ingestion layer
-- Stores full API payloads with metadata; never modified after insert.

CREATE TABLE IF NOT EXISTS ingest_runs (
    id          SERIAL PRIMARY KEY,
    resource    TEXT        NOT NULL,
    started_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    finished_at TIMESTAMPTZ,
    record_count INT,
    status      TEXT        NOT NULL DEFAULT 'running'
);

CREATE TABLE IF NOT EXISTS raw_records (
    id          SERIAL PRIMARY KEY,
    run_id      INT         NOT NULL REFERENCES ingest_runs(id),
    source_id   INT         NOT NULL,
    resource    TEXT        NOT NULL,
    payload     JSONB       NOT NULL,
    ingested_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_raw_records_resource_source
    ON raw_records (resource, source_id);
