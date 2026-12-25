import json
import io
import requests
from databricks.connect import DatabricksSession
from databricks.sdk import WorkspaceClient
from datetime import datetime, timezone

BASE_URL = "https://api.openf1.org/v1"
LANDING = "/Volumes/f1/bronze/landing"

spark = DatabricksSession.builder.getOrCreate()
w = WorkspaceClient()

# === Helper Functions ===

def fetch(endpoint:str) -> bytes:   #Making the api call and getting the csv
    response = requests.get(
        f"{BASE_URL}/{endpoint}",
        params={"csv": "true"},
        timeout=60
    )
    response.raise_for_status()
    return response.content

def upload(endpoint: str, data:bytes) -> str:  #upload the csv file to /Volumes
    timestamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    path = f"{LANDING}/{endpoint}/{endpoint}_{timestamp}.csv"
    w.files.upload(
        path,
        io.BytesIO(data),
        overwrite=True
    )
    return path  #the filepath created in /Volumes
    




# === Ingest ===

for endpoint in ["sessions", "drivers"]:
    path = upload(endpoint, fetch(endpoint))
    print(f"uploaded {path}")