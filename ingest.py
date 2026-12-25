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

def copy_into(endpoint: str):      #COPY INTO bronze.{endpoint}    
    result = spark.sql(f"""
        COPY INTO f1.bronze.{endpoint}
        FROM (
            SELECT * ,
            _metadata.file_modification_time AS fetched_at,
            _metadata.file_path              AS source_file
            FROM '{LANDING}/{endpoint}' 
        )
        FILEFORMAT = CSV
        FORMAT_OPTIONS ('header' = 'true', 'mergeSchema' = 'true')
        COPY_OPTIONS ('mergeSchema' = 'true')
    """).first()

    return result    #return just the first row, instead of the entire dataframe
    


# === Ingest ===

for endpoint in ["sessions", "drivers"]:
    # path = upload(endpoint, fetch(endpoint))
    result = copy_into(endpoint)
    # print(f"uploaded {path}")
    print(f"inserted {result.num_inserted_rows} rows")
