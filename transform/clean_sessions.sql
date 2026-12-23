INSERT INTO clean.sessions (
    session_key, session_name, session_type, year, date_end, date_start, location, gmt_offset, circuit_key, circuit_short_name, country_code, country_key, country_name, meeting_key, is_cancelled, loaded_at
)
SELECT DISTINCT ON (r.session_key)
    r.session_key,
    r.session_name,
    r.session_type,
    r.year,
    r.date_end,
    r.date_start,
    r.location,
    r.gmt_offset,
    r.circuit_key,
    r.circuit_short_name,
    r.country_code,
    r.country_key,
    r.country_name, 
    r.meeting_key,
    r.is_cancelled,
    s.fetched_at
FROM raw.sessions s,
    jsonb_to_record(s.payload) as r(
        session_key        INT,
        session_name       TEXT,
        session_type       TEXT,
        year               INT,
        date_end           TIMESTAMPTZ,
        date_start         TIMESTAMPTZ,
        location           TEXT,
        gmt_offset         INTERVAL,
        circuit_key        INT,
        circuit_short_name TEXT,      
        country_key        INT,
        country_code       TEXT,
        country_name       TEXT,
        meeting_key        INT,
        is_cancelled        BOOLEAN       
    )
ORDER BY r.session_key, s.fetched_at DESC
ON CONFLICT (session_key) DO UPDATE SET 
    session_name       = EXCLUDED.session_name,
    session_type       = EXCLUDED.session_type,
    year               = EXCLUDED.year,
    date_end           = EXCLUDED.date_end,
    date_start         = EXCLUDED.date_start,
    location           = EXCLUDED.location,
    gmt_offset         = EXCLUDED.gmt_offset,
    circuit_key        = EXCLUDED.circuit_key,
    circuit_short_name = EXCLUDED.circuit_short_name,
    country_key        = EXCLUDED.country_key,
    country_code       = EXCLUDED.country_code,
    country_name       = EXCLUDED.country_name,
    meeting_key        = EXCLUDED.meeting_key,
    is_cancelled       = EXCLUDED.is_cancelled,
    loaded_at          = EXCLUDED.loaded_at;

