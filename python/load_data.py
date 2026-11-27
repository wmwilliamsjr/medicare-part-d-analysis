"""
Loads the CMS Medicare Part D Prescriber dataset into MySQL.
Reads the CSV in chunks to avoid running out of memory.
Expect this to take 30-50 minutes for the full ~4 GB file.
"""
import pandas as pd
import mysql.connector
from mysql.connector import Error

import os
MYSQL_PASSWORD = os.environ["MYSQL_PASSWORD"]   # set first: $env:MYSQL_PASSWORD = "your-password"

CSV_PATH = "../data/part_d_prescribers.csv"
CHUNK_SIZE = 25000  # rows per batch — smaller for the larger 2024 file

INSERT_SQL = """
    INSERT INTO prescriber_drug (
        prscrbr_npi, prscrbr_last_org_name, prscrbr_first_name,
        prscrbr_city, prscrbr_state_abrvtn, prscrbr_state_fips,
        prscrbr_type, prscrbr_type_src, brnd_name, gnrc_name,
        tot_clms, tot_30day_fills, tot_day_suply, tot_drug_cst,
        tot_benes, ge65_sprsn_flag, ge65_tot_clms,
        ge65_tot_30day_fills, ge65_tot_drug_cst, ge65_tot_day_suply,
        ge65_bene_sprsn_flag, ge65_tot_benes
    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s,
              %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
"""

def load_chunk(cursor, df):
    """Insert one DataFrame chunk into MySQL."""
    # Replace pandas NaN with None so MySQL stores them as NULL
    df = df.where(pd.notnull(df), None)
    rows = df.values.tolist()
    cursor.executemany(INSERT_SQL, rows)

def main():
    conn = None
    try:
        conn = mysql.connector.connect(
            host="localhost",
            user="root",
            password=MYSQL_PASSWORD,
            database="medicare_part_d"
        )
        cursor = conn.cursor()
        print("Connected to MySQL.")
        print(f"Loading from: {CSV_PATH}")
        print(f"Chunk size: {CHUNK_SIZE:,} rows")
        print("-" * 60)

        rows_loaded = 0
        for chunk_num, chunk in enumerate(
            pd.read_csv(CSV_PATH, chunksize=CHUNK_SIZE, low_memory=False),
            start=1
        ):
            # Standardize CMS column names (Prscrbr_NPI) to our lowercase schema (prscrbr_npi)
            chunk.columns = [c.lower() for c in chunk.columns]
            load_chunk(cursor, chunk)
            conn.commit()
            rows_loaded += len(chunk)
            if chunk_num % 10 == 0 or chunk_num == 1:
                print(f"Chunk {chunk_num}: {rows_loaded:,} rows loaded")

        print("-" * 60)
        print(f"DONE. Total rows loaded: {rows_loaded:,}")

    except Error as e:
        print(f"MySQL error: {e}")
    except Exception as e:
        print(f"Other error: {e}")
    finally:
        if conn and conn.is_connected():
            cursor.close()
            conn.close()
            print("Connection closed.")

if __name__ == "__main__":
    main()