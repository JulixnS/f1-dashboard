import requests
import os
import psycopg
from dotenv import load_dotenv
from psycopg.types.json import Jsonb
from pathlib import Path 

BASE_URL = "https://api.openf1.org/v1"
load_dotenv()

# /sessions
response = requests.get(f"{BASE_URL}/sessions")
response.raise_for_status()
data = response.json()
print(f"Length: {len(data)}")

with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
    with conn.cursor() as cur:
        before = cur.execute("SELECT COUNT(*) FROM raw.sessions").fetchone()[0]
        cur.executemany("""
            INSERT INTO raw.sessions (session_key, payload) VALUES (%s, %s)
            ON CONFLICT (session_key) DO UPDATE
            SET payload = EXCLUDED.payload,
            fetched_at = now()
            """,
            [(record["session_key"],Jsonb(record)) for record in data]
        )
        after = cur.execute("SELECT COUNT(*) FROM raw.sessions").fetchone()[0]

inserted = after - before
updated = len(data) - inserted

print(f"raw.sessions: {inserted} inserted, {updated} updated ({after} total)")

with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
    conn.execute(Path("transform/clean_sessions.sql").read_text())



# /drivers

reponse = requests.get(f"{BASE_URL}/drivers")
response.raise_for_status()
data = response.json()

with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
    with conn.cursor() as cur:
        before = cur.execute("SELECT COUNT(*) FROM raw.drivers").fetchone()[0]
        cur.executemany("""
            INSERT INTO raw.drivers (session_key, driver_number, payload)
            VALUES (%s, %s, %s)
            ON CONFLICT DO UPDATE
            SET payload = EXCLUDE.payload,
                fetched_at = now()
        """, [(d["session_key"], d["driver_number"], Jsonb(d)) for d in data],
        )

with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
    conn.execute(Path("transform/clean_drivers.sql").read_text())