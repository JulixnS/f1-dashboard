CREATE SCHEMA IF NOT EXISTS clean;

CREATE TABLE clean.sessions(
    session_key        INT PRIMARY KEY,
    session_name       TEXT NOT NULL,
    session_type       TEXT NOT NULL,
    year               INT NOT NULL,
    date_end           TIMESTAMPTZ NOT NULL,
    date_start         TEXT NOT NULL,
    location           TEXT NOT NULL,
    gmt_offset         INTERVAL NOT NULL,
    circuit_key        INT NOT NULL,
    circuit_short_name TEXT NOT NULL,      
    country_key        INT NOT NULL,
    country_code       TEXT NOT NULL,
    country_name       TEXT NOT NULL,
    meeting_key        INT NOT NULL,
    is_cancelled        BOOLEAN NOT NULL,
    loaded_at          TIMESTAMPTZ NOT NULL
);