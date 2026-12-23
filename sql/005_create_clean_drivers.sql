CREATE TABLE clean.drivers (
    session_key     INT NOT NULL,
    driver_number   INT NOT NULL,
    meeting_key     INT NOT NULL,
    full_name       TEXT NOT NULL,
    first_name      TEXT,
    last_name       TEXT,
    broadcast_name  TEXT NOT NULL,
    name_acronym    TEXT NOT NULL,
    team_name       TEXT,
    team_colour     TEXT,
    country_code    TEXT,
    headshot_url    TEXT,
    loaded_at       TIMESTAMPTZ NOT NULL,
    PRIMARY KEY (session_key, driver_number)
);