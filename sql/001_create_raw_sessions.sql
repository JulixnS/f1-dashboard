CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE raw.sessions(
    id          BIGSERIAL PRIMARY KEY,
    fetched_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    payload     JSONB NOT NULL 
);