-- Normalized relational layer
-- Derived from raw_records; upserts keep repeated runs safe.

CREATE TABLE IF NOT EXISTS users (
    id           INT  PRIMARY KEY,
    username     TEXT NOT NULL,
    email        TEXT,
    first_name   TEXT,
    last_name    TEXT,
    phone        TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS posts (
    id           INT  PRIMARY KEY,
    user_id      INT  NOT NULL REFERENCES users(id),
    title        TEXT NOT NULL,
    body         TEXT,
    tags         TEXT[],
    reactions    INT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS comments (
    id           INT  PRIMARY KEY,
    post_id      INT  NOT NULL REFERENCES posts(id),
    user_id      INT  NOT NULL REFERENCES users(id),
    body         TEXT NOT NULL,
    likes        INT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
