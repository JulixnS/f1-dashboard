ALTER TABLE raw.sessions ADD COLUMN session_key INT;

UPDATE raw.sessions
SET session_key = (payload->>'session_key')::INT;

DELETE FROM raw.sessions a 
USING raw.sessions b 
WHERE a.session_key = b.session_key
    AND a.id < b.id;

ALTER TABLE raw.sessions
ALTER COLUMN session_key SET NOT NULL;
ALTER TABLE raw.sessions ADD CONSTRAINT
    raw_sessions_session_key_unique
    UNIQUE(session_key);