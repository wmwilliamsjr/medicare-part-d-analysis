"""
export_florida.py — Exports Florida Medicare Part D rows from MySQL to CSV
for upload to Databricks Community Edition.
"""
import pandas as pd
import mysql.connector

import os
MYSQL_PASSWORD = os.environ["MYSQL_PASSWORD"]   # set first: $env:MYSQL_PASSWORD = "your-password"

OUTPUT_PATH = "../data/florida_part_d.csv"

print("Connecting to MySQL...")
conn = mysql.connector.connect(
    host="localhost",
    user="root",
    password=MYSQL_PASSWORD,
    database="medicare_part_d"
)

print("Querying Florida rows (this may take a minute)...")
df = pd.read_sql(
    "SELECT * FROM prescriber_drug WHERE prscrbr_state_abrvtn = 'FL'",
    conn
)
conn.close()

print(f"Got {len(df):,} rows. Saving to {OUTPUT_PATH}...")
df.to_csv(OUTPUT_PATH, index=False)
print(f"Done. File size: {df.memory_usage(deep=True).sum() / 1e6:.1f} MB in memory.")