INSERT INTO clean.drivers(
    session_key,      
    driver_number,    
    meeting_key,      
    full_name,        
    first_name,
    last_name,
    broadcast_name,   
    name_acronym,     
    team_name,
    team_colour,
    country_code,
    headshot_url,
    loaded_at        
)
SELECT
    r.session_key,
    r.driver_name,
    r.meeting_key,
    r.full_name,
    r.first_name,
    r.last_name,
    r.broadcast_name,
    r.name_acronym,
    r.team_name,
    '#' || r.team_colour,
    r.country_code,
    r.headshot_url
    d.fetched_at

FROM raw.drivers d,
    jsonb_to_record(d.payload) as r (
        session_key     INT,
        driver_number   INT,
        meeting_key     INT, 
        full_name       TEXT,
        first_name      TEXT,
        last_name       TEXT,
        broadcast_name  TEXT,
        name_acronym    TEXT,
        team_name       TEXT,
        team_colour     TEXT,
        country_code    TEXT,
        headshot_url    TEXT
    )
ON CONFLICT (session_key, driver_number) DO UPDATE SET
    meeting_key    = EXCLUDED.meeting_key,
    full_name      = EXCLUDED.full_name,
    first_name     = EXCLUDED.first_name,
    last_name      = EXCLUDED.last_name,
    broadcast_name = EXCLUDED.broadcast_name,
    name_acronym   = EXCLUDED.name_acronym,
    team_name      = EXCLUDED.team_name,
    team_colour    = EXCLUDED.team_colour,
    country_code   = EXCLUDED.country_code,
    headshot_url   = EXCLUDED.headshot_url,
    loaded_at      = EXCLUDED.loaded_at;