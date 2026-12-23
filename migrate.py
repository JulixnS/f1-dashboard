import os
from pathlib import Path
import psycopg
from dotenv import load_dotenv

load_dotenv()

with psycopg.connect(os.environ["DATABASE_URL"]) as conn:
    conn.execute("""
        CREATE TABLE IF NOT EXISTS schema_migrations (
        filename TEXT PRIMARY KEY, applied_at TIMESTAMPTZ NOT NULL DEFAULT now())
    """)

    applied = {r[0] for r in conn.execute("SELECT filename FROM schema_migrations")}          #list of migrations that have already been applied
    for path in sorted(Path("sql").glob("*.sql")):
        if path.name in applied:
            continue
        else:
            print(f"Applying {path.name}")
            conn.execute(path.read_text())
            conn.execute("INSERT INTO schema_migrations (filename) VALUES (%s)", (path.name,))  #insert the current migration into the db to keep track of it

print("Migrations up to date")