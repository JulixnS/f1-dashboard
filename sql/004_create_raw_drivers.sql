CREATE TABLE IF NOT EXISTS raw.drivers(
    id            BIGSERIAL PRIMARY KEY,
    session_key   INT NOT NULL,
    driver_number INT NOT NULL,
    fetched_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    payload       JSONB NOT NULL,
    UNIQUE (session_key, driver_number)

)